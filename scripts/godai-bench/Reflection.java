import godai.local.GodaiReflection;
import java.nio.file.*;

class Reflection {
    public static void main(String[] args) throws Exception {
        var parser = GodaiReflection.Companion;
        if (parser.parse("Was macht ihr?") != null || parser.parse("Gegencheck: ").getValid() ||
            parser.parse("Cross-check: " + "ü".repeat(600) + "?").getValid()) throw new AssertionError();
        for (String line : Files.readAllLines(Path.of(args[0]))) {
            String[] r = line.split("\t");
            var check = parser.parse(r[1]);
            if (!check.getValid() || !check.getFirst().equals(r[2]) || !check.getSecond().equals(r[3]) ||
                check.resolve("Yes and no", "Yes") != null || check.resolve("", "") != null ||
                check.resolve("Nein", "Nein, aber ja") != null) throw new AssertionError();
            String first = check.verdict(r[5]);
            String result = check.resolve(r[5],r[6]) == null ? "~" : first;
            System.out.println(String.join(" ", r[0], r[4], first == null ? "~" : first, result));
        }
    }
}
