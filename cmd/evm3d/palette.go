package main

import (
	"fmt"
	"image"
	"image/color"
	"image/png"
	"os"
	"strings"
)

// pixel byte = material << 4 | brightness
var base = [8][3]int{
	{70, 64, 88},    // ceiling slab
	{120, 100, 80},  // floor slab
	{50, 42, 36},    // floor groove
	{178, 78, 52},   // brick
	{130, 125, 112}, // mortar
	{120, 128, 150}, // pillar stone
	{80, 84, 98},    // pillar mortar
	{30, 27, 40},    // ceiling groove
}

func rgb(p byte) (r, g, b int) {
	m, s := int(p>>4), int(p&15)
	if m >= len(base) {
		m = 0
	}
	return base[m][0] * s / 15, base[m][1] * s / 15, base[m][2] * s / 15
}

func ansi256(r, g, b int) int {
	c := func(v int) int { return (v*5 + 127) / 255 }
	return 16 + 36*c(r) + 6*c(g) + c(b)
}

func draw(frame string, w, h int, truecolor bool) string {
	var sb strings.Builder
	sb.WriteString("\x1b[H")
	var last [2]int
	for r := 0; r < h; r++ {
		for c := 0; c < w; c++ {
			tr, tg, tb := rgb(frame[2*r*w+c])
			br, bg, bb := rgb(frame[(2*r+1)*w+c])
			var fg, bgc int
			if truecolor {
				fg, bgc = tr<<16|tg<<8|tb, br<<16|bg<<8|bb
			} else {
				fg, bgc = ansi256(tr, tg, tb), ansi256(br, bg, bb)
			}
			if fg != last[0] || bgc != last[1] || (r == 0 && c == 0) {
				if truecolor {
					fmt.Fprintf(&sb, "\x1b[38;2;%d;%d;%d;48;2;%d;%d;%dm", tr, tg, tb, br, bg, bb)
				} else {
					fmt.Fprintf(&sb, "\x1b[38;5;%d;48;5;%dm", fg, bgc)
				}
				last = [2]int{fg, bgc}
			}
			sb.WriteString("▀")
		}
		sb.WriteString("\x1b[0m\r\n")
		last = [2]int{-1, -1}
	}
	return sb.String()
}

func snapshot(path, frame string, w, h int) error {
	const k = 8
	img := image.NewRGBA(image.Rect(0, 0, w*k, 2*h*k))
	for y := 0; y < 2*h*k; y++ {
		for x := 0; x < w*k; x++ {
			r, g, b := rgb(frame[(y/k)*w+x/k])
			img.Set(x, y, color.RGBA{uint8(r), uint8(g), uint8(b), 255})
		}
	}
	f, err := os.Create(path)
	if err != nil {
		return err
	}
	defer f.Close()
	return png.Encode(f, img)
}
