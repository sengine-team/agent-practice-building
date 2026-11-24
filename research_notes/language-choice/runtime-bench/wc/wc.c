/* Word count: read whole file, lowercase bytes, split on whitespace, open-addressing hash table. */
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { const char *k; long n; } Slot;
static size_t cap = 1024, used = 0;
static Slot *tab;
static unsigned long hash(const char *s) { unsigned long h = 1469598103934665603UL; while (*s) { h ^= (unsigned char)*s++; h *= 1099511628211UL; } return h; }
static void put(const char *k, long add);
static void grow(void) {
    Slot *old = tab; size_t oc = cap; cap *= 2; used = 0; tab = calloc(cap, sizeof *tab);
    for (size_t i = 0; i < oc; i++) if (old[i].k) put(old[i].k, old[i].n);
    free(old);
}
static void put(const char *k, long add) {
    if (2 * (used + 1) > cap) grow();
    size_t i = hash(k) & (cap - 1);
    while (tab[i].k && strcmp(tab[i].k, k) != 0) i = (i + 1) & (cap - 1);
    if (!tab[i].k) { tab[i].k = k; used++; }
    tab[i].n += add;
}
int main(int argc, char **argv) {
    FILE *f = fopen(argv[1], "rb"); fseek(f, 0, SEEK_END); long sz = ftell(f); rewind(f);
    char *buf = malloc(sz + 1); if (fread(buf, 1, sz, f) != (size_t)sz) return 1; buf[sz] = 0; fclose(f);
    tab = calloc(cap, sizeof *tab);
    long total = 0; char *p = buf, *end = buf + sz;
    while (p < end) {
        while (p < end && isspace((unsigned char)*p)) p++;
        if (p >= end) break;
        char *w = p;
        while (p < end && !isspace((unsigned char)*p)) { *p = (char)tolower((unsigned char)*p); p++; }
        *p++ = 0; put(w, 1); total++;
    }
    const char *bw = NULL; long bn = -1;
    for (size_t i = 0; i < cap; i++) if (tab[i].k && (tab[i].n > bn || (tab[i].n == bn && strcmp(tab[i].k, bw) < 0))) { bw = tab[i].k; bn = tab[i].n; }
    printf("%ld %zu %s %ld\n", total, used, bw, bn);
    return 0;
}
