package main

import (
	"image"
	"image/color"
	"image/gif"
	"math/big"
	"os"
)

var walk = []struct{ key, ticks int }{
	{1, 8}, {6, 40}, {1, 40}, {5, 30}, {1, 24}, {3, 16}, {6, 70}, {1, 30}, {7, 10}, {8, 20}, {7, 10}, {5, 60},
}

func writeGIF(rpc, addr, path string, w, h int) error {
	const scale, chunk = 4, 8
	pal := make(color.Palette, 256)
	for i := range pal {
		r, g, b := rgb(byte(i))
		pal[i] = color.RGBA{uint8(r), uint8(g), uint8(b), 255}
	}
	s := state{big.NewInt(spawn), big.NewInt(spawn), big.NewInt(0), big.NewInt(0)}
	out := &gif.GIF{}
	for _, seg := range walk {
		for left := seg.ticks; left > 0; left -= chunk {
			next, frames, err := call(rpc, addr, s, seg.key, min(left, chunk), w, h)
			if err != nil {
				return err
			}
			s = next
			for _, f := range frames {
				img := image.NewPaletted(image.Rect(0, 0, w*scale, 2*h*scale), pal)
				for y := 0; y < 2*h*scale; y++ {
					for x := 0; x < w*scale; x++ {
						img.Pix[y*img.Stride+x] = f[(y/scale)*w+x/scale]
					}
				}
				out.Image = append(out.Image, img)
				out.Delay = append(out.Delay, 5)
			}
		}
	}
	f, err := os.Create(path)
	if err != nil {
		return err
	}
	defer f.Close()
	return gif.EncodeAll(f, out)
}
