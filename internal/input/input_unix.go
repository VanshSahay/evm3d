//go:build darwin || linux

package input

import (
	"syscall"
	"unsafe"
)

func getFlags(fd int) (int, error) {
	flags, _, err := syscall.Syscall(syscall.SYS_FCNTL, uintptr(fd), syscall.F_GETFL, 0)
	if err != 0 {
		return 0, err
	}
	return int(flags), nil
}

func setNonBlocking(fd int, nonblocking bool) error {
	flag, err := getFlags(fd)
	if err != nil {
		return err
	}

	if nonblocking {
		flag |= syscall.O_NONBLOCK
	} else {
		flag &^= syscall.O_NONBLOCK
	}

	_, _, err2 := syscall.Syscall(syscall.SYS_FCNTL, uintptr(fd), syscall.F_SETFL, uintptr(flag))
	if err2 != 0 {
		return err2
	}

	_ = unsafe.Sizeof(flag)
	return nil
}
