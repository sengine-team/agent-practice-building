// 8 chunks split at whitespace; rayon counts each chunk into its own map, then maps are merged.
use rayon::prelude::*;
use std::collections::HashMap;

fn chunks(text: &str, n: usize) -> Vec<&str> {
    let b = text.as_bytes();
    let mut out = Vec::new();
    let mut start = 0;
    for i in 1..=n {
        let mut end = if i == n { b.len() } else { (b.len() * i / n).max(start) };
        while end < b.len() && !b[end].is_ascii_whitespace() { end += 1; }
        out.push(&text[start..end]);
        start = end;
    }
    out
}

fn main() {
    let path = std::env::args().nth(1).expect("path");
    let text = std::fs::read_to_string(path).expect("read");
    let counts: HashMap<String, usize> = chunks(&text, 8)
        .par_iter()
        .map(|c| {
            let lower = c.to_lowercase();
            let mut m: HashMap<String, usize> = HashMap::new();
            for w in lower.split_whitespace() { *m.entry(w.to_owned()).or_insert(0) += 1; }
            m
        })
        .reduce(HashMap::new, |mut a, b| { for (k, v) in b { *a.entry(k).or_insert(0) += v; } a });
    let total: usize = counts.values().sum();
    let (w, n) = counts.iter().max_by(|a, b| a.1.cmp(b.1).then(b.0.cmp(a.0))).unwrap();
    println!("{} {} {} {}", total, counts.len(), w, n);
}
