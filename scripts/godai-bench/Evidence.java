import godai.local.GodaiConversationMemory;
import java.nio.file.*;
import java.util.List;
import kotlin.Pair;

class Evidence {
    public static void main(String[] args) throws Exception {
        int wrong = 0;
        for (String line : Files.readAllLines(Path.of(args[0]))) {
            String[] row = line.split("\t");
            var memory = new GodaiConversationMemory.Snapshot();
            for (int i = 2; i < row.length; i++) memory = memory.advance(row[i]);
            var value = memory.checked(row[1], row.length == 2 ? null : row[row.length-1]);
            String answer = value == null ? "~" : value;
            System.out.println(answer);
            if (!answer.contains(row[0])) wrong++;
        }
        var current = new GodaiConversationMemory.Snapshot().advance("Ida wohnt in Linz.");
        if (!current.filtered(List.of(new Pair<>("In welcher Stadt lebt Ida derzeit?", "Graz."))).isEmpty())
            throw new AssertionError("stale answer");
        if (wrong > 0) System.exit(1);
    }
}
