package godai.local;

import java.io.File;
import java.util.List;

public class E5Memory {
    static void check(boolean ok) {
        if (!ok) throw new AssertionError();
    }

    public static void main(String[] args) {
        System.loadLibrary("godai_e5");
        var root = new File(args[0]);
        var vocab = new File(root, "e5.vocab");
        var fresh = new GodaiConversationMemory.Snapshot();
        var history = fresh.advance("Lio lebt in Bern.").advance("Der Geburtsort von Lio ist Essen.")
                .advance("Die Lieblingsfarbe von Lio ist Blau.");
        var q = "Wo lebt Lio momentan?";
        var facts = history.candidates(q);
        check(facts.size() == 3 && fresh.candidates(q).isEmpty());
        try (var encoder = new GodaiE5(new File(root, "e5.bin"))) {
            var hit = encoder.rank(vocab, q, facts, () -> true);
            check("Lio lebt in Bern".equals(hit));
            check(encoder.rank(vocab, q, facts, () -> false) == null);
            check(encoder.rank(vocab, "Where does Lio currently live?", facts, () -> true) == null);
            check(encoder.rank(vocab, q, List.of(hit, hit), () -> true) == null);
            check(encoder.rank(new File(root, "missing"), q, facts, () -> true) == null);
            var context = history.contextual(List.of(), q, hit);
            check(context.get(context.size()-1).getFirst().equals(hit));
            check(history.candidates("Liona?").isEmpty());
            var updated = history.advance("Korrektur: Lio lebt in Bonn.");
            check(!updated.candidates(q).contains(hit));
            check(updated.contextual(List.of(), q, hit).stream().noneMatch(p -> p.getFirst().equals(hit)));
            check(!history.advance("Lio lebt in Graz.").candidates(q).contains(hit));
            System.out.println("Kotlin/JNI: rank, context, correction, conflict, entity, reset, tie, weak, stop, missing OK");
        }
    }
}
