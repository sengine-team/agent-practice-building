// 8 chunks split at whitespace; one goroutine per chunk counts into its own map; maps merged.
package main

import (
	"fmt"
	"os"
	"strings"
	"sync"
	"unicode"
)

func main() {
	b, err := os.ReadFile(os.Args[1])
	if err != nil {
		panic(err)
	}
	text := string(b)
	const n = 8
	parts := make([]map[string]int, n)
	var wg sync.WaitGroup
	start := 0
	for i := 1; i <= n; i++ {
		end := len(text)
		if i < n {
			end = max(len(text)*i/n, start)
			for end < len(text) && !unicode.IsSpace(rune(text[end])) {
				end++
			}
		}
		chunk := text[start:end]
		start = end
		wg.Add(1)
		go func(i int, chunk string) {
			defer wg.Done()
			m := map[string]int{}
			for _, w := range strings.Fields(strings.ToLower(chunk)) {
				m[w]++
			}
			parts[i] = m
		}(i-1, chunk)
	}
	wg.Wait()
	counts := parts[0]
	for _, m := range parts[1:] {
		for w, c := range m {
			counts[w] += c
		}
	}
	total, bw, bn := 0, "", -1
	for w, c := range counts {
		total += c
		if c > bn || (c == bn && w < bw) {
			bw, bn = w, c
		}
	}
	fmt.Println(total, len(counts), bw, bn)
}
