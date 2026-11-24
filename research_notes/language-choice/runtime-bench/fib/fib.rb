def fib(n) = n < 2 ? n : fib(n - 1) + fib(n - 2)
puts fib((ARGV[0] || 32).to_i)
