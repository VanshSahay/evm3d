package input

import (
	"os"
	"sync"
	"time"

	"golang.org/x/term"
)

const (
	KeyUp    = 1000
	KeyDown  = 1001
	KeyLeft  = 1002
	KeyRight = 1003
)

type Input struct {
	oldState *term.State
	keys     map[rune]time.Time
	mu       sync.RWMutex
	done     chan struct{}
}

func New() (*Input, error) {
	oldState, err := term.MakeRaw(int(os.Stdin.Fd()))
	if err != nil {
		return nil, err
	}

	inp := &Input{
		oldState: oldState,
		keys:     make(map[rune]time.Time),
		done:     make(chan struct{}),
	}

	// Start background input reader
	go inp.readLoop()

	return inp, nil
}

func (i *Input) Close() error {
	close(i.done)
	if i.oldState != nil {
		return term.Restore(int(os.Stdin.Fd()), i.oldState)
	}
	return nil
}

func (i *Input) readLoop() {
	fd := int(os.Stdin.Fd())
	setNonBlocking(fd, false) // Use blocking reads in background

	for {
		select {
		case <-i.done:
			return
		default:
		}

		var buf [3]byte
		n, err := os.Stdin.Read(buf[:])
		if err != nil || n == 0 {
			time.Sleep(time.Millisecond)
			continue
		}

		var key rune

		if n == 1 {
			key = rune(buf[0])
		} else if n == 3 && buf[0] == 27 && buf[1] == '[' {
			switch buf[2] {
			case 'A':
				key = KeyUp
			case 'B':
				key = KeyDown
			case 'C':
				key = KeyRight
			case 'D':
				key = KeyLeft
			default:
				continue
			}
		} else {
			continue
		}

		// Ctrl+C handling
		if key == 3 {
			i.mu.Lock()
			i.keys['q'] = time.Now()
			i.mu.Unlock()
			continue
		}

		// Convert uppercase to lowercase
		if key >= 'A' && key <= 'Z' {
			key = key + 32
		}

		i.mu.Lock()
		i.keys[key] = time.Now()
		i.mu.Unlock()
	}
}

func (i *Input) Update() {
	// Clean up old keys (not pressed in last 200ms)
	// This longer timeout helps keep keys "held" when terminal auto-repeats
	i.mu.Lock()
	defer i.mu.Unlock()

	now := time.Now()
	for key, pressTime := range i.keys {
		if now.Sub(pressTime) > 200*time.Millisecond {
			delete(i.keys, key)
		}
	}
}

func (i *Input) IsPressed(key rune) bool {
	i.mu.RLock()
	defer i.mu.RUnlock()

	pressTime, exists := i.keys[key]
	if !exists {
		return false
	}

	// Key is considered pressed if it was pressed in the last 200ms
	// This allows for terminal key repeat delays
	return time.Since(pressTime) < 200*time.Millisecond
}
