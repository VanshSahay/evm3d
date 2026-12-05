package main

import (
	"math/big"
	"os"
	"testing"
)

// set EVM3D_RPC to a node with state overrides, e.g. anvil
func TestCallOverRPC(t *testing.T) {
	rpc := os.Getenv("EVM3D_RPC")
	if rpc == "" {
		t.Skip("EVM3D_RPC not set")
	}
	s := state{big.NewInt(spawn), big.NewInt(spawn), big.NewInt(0), big.NewInt(0)}
	next, frames, err := call(rpc, "0x00000000000000000000000000000000d3d3d3d3", s, 1, 3, 80, 24)
	if err != nil {
		t.Fatal(err)
	}
	if next.x.Cmp(s.x) <= 0 {
		t.Fatalf("W did not move +x: %v -> %v", s.x, next.x)
	}
	if len(frames) != 3 || len(frames[2]) != 80*2*24 {
		t.Fatalf("want 3 frames of 80x48 pixels, got %d", len(frames))
	}
}
