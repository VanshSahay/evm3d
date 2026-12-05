// evm3d renders each frame with one eth_call; the contract code rides along as a state override.
package main

import (
	"bytes"
	_ "embed"
	"encoding/hex"
	"encoding/json"
	"flag"
	"fmt"
	"math/big"
	"net/http"
	"os"
	"strings"
	"time"

	"github.com/VanshSahay/evm3d/internal/input"
	"golang.org/x/term"
)

//go:embed dungeon.hex
var runtimeHex string

const selector = "c83da75c" // frames(int256,int256,uint256,int256,uint8,uint256,uint256,uint256)

// public RPCs sometimes stall
var httpc = &http.Client{Timeout: 4 * time.Second}

const spawn = 8 * 65536

type state struct{ x, z, yaw, pitch *big.Int }

func word(v *big.Int) string {
	if v.Sign() < 0 {
		v = new(big.Int).Add(v, new(big.Int).Lsh(big.NewInt(1), 256))
	}
	return fmt.Sprintf("%064x", v)
}

func signed(b []byte) *big.Int {
	v := new(big.Int).SetBytes(b)
	if b[0]&0x80 != 0 {
		v.Sub(v, new(big.Int).Lsh(big.NewInt(1), 256))
	}
	return v
}

func call(rpc, addr string, s state, key, n, w, h int) (state, []string, error) {
	data := "0x" + selector + word(s.x) + word(s.z) + word(s.yaw) + word(s.pitch) +
		word(big.NewInt(int64(key))) + word(big.NewInt(int64(n))) + word(big.NewInt(int64(w))) + word(big.NewInt(int64(h)))
	req, _ := json.Marshal(map[string]any{
		"jsonrpc": "2.0", "id": 1, "method": "eth_call",
		"params": []any{
			map[string]string{"to": addr, "data": data},
			"latest",
			map[string]any{addr: map[string]string{"code": "0x" + strings.TrimPrefix(strings.TrimSpace(runtimeHex), "0x")}},
		},
	})
	resp, err := httpc.Post(rpc, "application/json", bytes.NewReader(req))
	if err != nil {
		return s, nil, err
	}
	defer resp.Body.Close()
	var r struct {
		Result string `json:"result"`
		Error  *struct{ Message string }
	}
	if err := json.NewDecoder(resp.Body).Decode(&r); err != nil {
		return s, nil, err
	}
	if r.Error != nil {
		return s, nil, fmt.Errorf("rpc: %s", r.Error.Message)
	}
	out, err := hex.DecodeString(strings.TrimPrefix(r.Result, "0x"))
	if err != nil || len(out) < 5*32 {
		return s, nil, fmt.Errorf("bad eth_call result")
	}
	// head: x, z, yaw, pitch, bytes offset
	off := int(new(big.Int).SetBytes(out[4*32 : 5*32]).Int64())
	ln := int(new(big.Int).SetBytes(out[off : off+32]).Int64())
	all := string(out[off+32 : off+32+ln])
	size := w * 2 * h
	var frames []string
	for i := 0; i+size <= len(all); i += size {
		frames = append(frames, all[i:i+size])
	}
	return state{signed(out[0:32]), signed(out[32:64]), new(big.Int).SetBytes(out[64:96]), signed(out[96:128])}, frames, nil
}

func fail(err error, rpc string) {
	fmt.Fprintf(os.Stderr, "%v\n\n%s did not answer the eth_call. It must support state overrides and ~50M gas calls.\n"+
		"Try another endpoint with -rpc, or run a local node: anvil --gas-limit 100000000 --code-size-limit 100000\n", err, rpc)
	os.Exit(1)
}

func main() {
	rpc := flag.String("rpc", "https://ethereum-rpc.publicnode.com", "JSON-RPC endpoint: any node that supports eth_call state overrides (e.g. a local anvil)")
	addr := flag.String("addr", "0x00000000000000000000000000000000d3d3d3d3", "address the code is overridden at")
	n := flag.Int("n", 0, "frames per eth_call (0 = 1 for a local node, 8 for a remote one)")
	fps := flag.Int("fps", 30, "playback frame rate")
	snap := flag.String("snap", "", "write one frame to this PNG and exit")
	gifPath := flag.String("gif", "", "play a scripted walkthrough and write it to this GIF, then exit")
	at := flag.String("at", "8,8,0,0", "with -snap: x,z (tiles), yaw (16384 per turn), pitch (Q16)")
	flag.Parse()
	truecolor := os.Getenv("COLORTERM") == "truecolor" || os.Getenv("COLORTERM") == "24bit"
	// remote nodes: batch frames and render smaller
	local := strings.Contains(*rpc, "127.0.0.1") || strings.Contains(*rpc, "localhost")
	maxW, maxH := 80, 24
	if local {
		maxW, maxH = 160, 50
	}
	if *n == 0 {
		*n = 8
		if local {
			*n = 1
		}
	}

	if *gifPath != "" {
		if err := writeGIF(*rpc, *addr, *gifPath, 128, 40); err != nil {
			fail(err, *rpc)
		}
		return
	}

	if *snap != "" {
		var x, z float64
		var yaw, pitch int64
		fmt.Sscanf(*at, "%f,%f,%d,%d", &x, &z, &yaw, &pitch)
		s := state{big.NewInt(int64(x * 65536)), big.NewInt(int64(z * 65536)), big.NewInt(yaw), big.NewInt(pitch)}
		_, frames, err := call(*rpc, *addr, s, 0, 1, maxW, maxH)
		if err == nil {
			err = snapshot(*snap, frames[0], maxW, maxH)
		}
		if err != nil {
			fail(err, *rpc)
		}
		return
	}

	inp, err := input.New()
	if err != nil {
		fmt.Fprintln(os.Stderr, "evm3d needs an interactive terminal:", err)
		os.Exit(1)
	}
	defer inp.Close()

	s := state{big.NewInt(spawn), big.NewInt(spawn), big.NewInt(0), big.NewInt(0)}
	keys := []struct {
		k rune
		c int
	}{{'w', 1}, {'s', 2}, {'a', 3}, {'d', 4}, {input.KeyLeft, 5}, {input.KeyRight, 6}, {input.KeyUp, 7}, {input.KeyDown, 8}}

	pressed := func() int {
		inp.Update()
		for _, k := range keys {
			if inp.IsPressed(k.k) {
				return k.c
			}
		}
		return 0
	}
	w, h, _ := term.GetSize(int(os.Stdout.Fd()))
	if w < 20 || h < 6 {
		w, h = 80, 24
	}
	w, h = min(w, maxW), min(h-1, maxH)

	type batch struct {
		s      state
		frames []string
		ms     int64
		err    error
	}
	fetch := func(s state, key int) <-chan batch {
		ch := make(chan batch, 1)
		go func() {
			t := time.Now()
			var next state
			var frames []string
			var err error
			for try := 0; try < 3; try++ {
				if next, frames, err = call(*rpc, *addr, s, key, *n, w, h); err == nil {
					break
				}
			}
			ch <- batch{next, frames, time.Since(t).Milliseconds(), err}
		}()
		return ch
	}

	pending := fetch(s, 0)
	for !inp.IsPressed('q') {
		b := <-pending
		if b.err != nil {
			inp.Close()
			fail(b.err, *rpc)
		}
		pending = fetch(b.s, pressed())
		for _, f := range b.frames {
			if inp.IsPressed('q') {
				break
			}
			fmt.Print(draw(f, w, h, truecolor) +
				fmt.Sprintf("eth_call %dms/%d frames  WASD move, arrows look, q quit", b.ms, len(b.frames)))
			time.Sleep(time.Second / time.Duration(*fps))
		}
	}
	fmt.Print("\x1b[2J\x1b[H")
}
