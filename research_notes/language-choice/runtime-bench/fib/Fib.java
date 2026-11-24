public class Fib {
    static long fib(long n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
    public static void main(String[] a) {
        long n = a.length > 0 ? Long.parseLong(a[0]) : 32;
        System.out.println(fib(n));
    }
}
