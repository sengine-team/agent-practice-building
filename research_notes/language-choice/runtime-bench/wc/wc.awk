{ for (i = 1; i <= NF; i++) { c[tolower($i)]++; t++ } }
END { bn = -1; for (w in c) { d++; if (c[w] > bn || (c[w] == bn && w < bw)) { bw = w; bn = c[w] } } print t, d, bw, bn }
