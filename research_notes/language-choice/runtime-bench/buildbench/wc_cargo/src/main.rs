use std::collections::HashMap;
fn main() {
    let path = std::env::args().nth(1).expect("path");
    let text = std::fs::read_to_string(path).expect("read").to_lowercase();
    let mut counts: HashMap<&str, usize> = HashMap::new();
    let mut total = 0usize;
    for w in text.split_whitespace() { *counts.entry(w).or_insert(0) += 1; total += 1; }
    let (w, n) = counts.iter().max_by(|a, b| a.1.cmp(b.1).then(b.0.cmp(a.0))).unwrap();
    println!("{} {} {} {}", total, counts.len(), w, n);
}
