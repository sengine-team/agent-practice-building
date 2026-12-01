fn fib(n: u64) -> u64 { if n < 2 { n } else { fib(n - 1) + fib(n - 2) } }
fn main() {
    let n: u64 = std::env::args().nth(1).map_or(32, |s| s.parse().unwrap());
    println!("{}", fib(n));
}
