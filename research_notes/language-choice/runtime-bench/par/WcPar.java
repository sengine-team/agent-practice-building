// 8 chunks split at whitespace; a parallel stream counts each chunk into its own map; maps merged.
import java.nio.file.*;
import java.util.*;
import java.util.stream.*;
public class WcPar {
    public static void main(String[] a) throws Exception {
        String text = Files.readString(Path.of(a[0]));
        int n = 8; List<String> chunks = new ArrayList<>(); int start = 0;
        for (int i = 1; i <= n; i++) {
            int end = i == n ? text.length() : Math.max((int) ((long) text.length() * i / n), start);
            while (end < text.length() && !Character.isWhitespace(text.charAt(end))) end++;
            chunks.add(text.substring(start, end)); start = end;
        }
        Map<String, Long> counts = chunks.parallelStream().map(c -> {
            Map<String, Long> m = new HashMap<>();
            for (String w : c.toLowerCase(Locale.ROOT).split("\\s+")) if (!w.isEmpty()) m.merge(w, 1L, Long::sum);
            return m;
        }).reduce(new HashMap<>(), (x, y) -> { Map<String, Long> r = new HashMap<>(x); y.forEach((k, v) -> r.merge(k, v, Long::sum)); return r; });
        long total = counts.values().stream().mapToLong(Long::longValue).sum();
        Map.Entry<String, Long> best = Collections.max(counts.entrySet(),
            Map.Entry.<String, Long>comparingByValue().thenComparing(Map.Entry.<String, Long>comparingByKey().reversed()));
        System.out.println(total + " " + counts.size() + " " + best.getKey() + " " + best.getValue());
    }
}
