import java.nio.file.*;
import java.util.*;
public class Wc {
    public static void main(String[] a) throws Exception {
        String text = Files.readString(Path.of(a[0])).toLowerCase(Locale.ROOT);
        Map<String, Integer> counts = new HashMap<>();
        long total = 0;
        for (String w : text.split("\\s+")) { if (w.isEmpty()) continue; counts.merge(w, 1, Integer::sum); total++; }
        Map.Entry<String, Integer> best = Collections.max(counts.entrySet(),
            Map.Entry.<String, Integer>comparingByValue().thenComparing(Map.Entry.<String, Integer>comparingByKey().reversed()));
        System.out.println(total + " " + counts.size() + " " + best.getKey() + " " + best.getValue());
    }
}
