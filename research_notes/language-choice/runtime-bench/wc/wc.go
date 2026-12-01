package main

import (
	"fmt"
	"os"
	"strings"
)

func main() {
	b, err := os.ReadFile(os.Args[1])
	if err != nil {
		panic(err)
	}
	counts := map[string]int{}
	words := strings.Fields(strings.ToLower(string(b)))
	for _, w := range words {
		counts[w]++
	}
	bw, bn := "", -1
	for w, n := range counts {
		if n > bn || (n == bn && w < bw) {
			bw, bn = w, n
		}
	}
	fmt.Println(len(words), len(counts), bw, bn)
}
