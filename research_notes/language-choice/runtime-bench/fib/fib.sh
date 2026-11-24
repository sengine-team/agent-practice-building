# POSIX shell: result in global R, explicit stack via locals-free recursion
fib() {
  if [ "$1" -lt 2 ]; then R=$1; return; fi
  fib $(( $1 - 1 )); _a=$R
  set -- "$1" "$_a"
  fib $(( $1 - 2 )); R=$(( $2 + R ))
}
fib "${1:-20}"; echo "$R"
