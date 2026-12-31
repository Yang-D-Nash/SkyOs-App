import godai.local.GodaiConversationMemory;
import kotlin.Pair;
import java.nio.file.*;
import java.util.*;

class GodaiMemoryCheck {
    public static void main(String[] args) throws Exception {
        var rows = Files.readAllLines(Path.of(args[0]));
        int failures = 0;
        for (int i = 0; i < rows.size(); ++i) {
            var fields = rows.get(i).split("\t");
            var turns = new ArrayList<Pair<String,String>>();
            for (int j = 2; j < fields.length; ++j) turns.add(new Pair<>(fields[j], "Drehort: Berlin"));
            var actual = GodaiConversationMemory.INSTANCE.reply(fields[1], turns);
            if (!fields[0].equalsIgnoreCase(actual == null ? "~" : actual)) {
                System.out.println("case " + (i + 1) + ": " + actual);
                failures++;
            }
        }
        System.out.println("Kotlin: " + (rows.size()-failures) + "/" + rows.size());
        var dialog = new ArrayList<>(List.of(new Pair<>("Drehort: Bonn", "OK"),
            new Pair<>("Wo drehen wir?", "Bonn"), new Pair<>("Zimmer: 7", "OK"),
            new Pair<>("Korrektur: Drehort: Wien", "Bonn")));
        var memory = GodaiConversationMemory.INSTANCE;
        if (!memory.context(dialog).equals(List.of(new Pair<>("Zimmer: 7", "OK"),
                new Pair<>("Korrektur: Drehort: Wien", "OK")))) throw new AssertionError("obsolete");
        dialog.add(new Pair<>("Drehort: Hamburg", "OK"));
        if (!memory.context(dialog).equals(List.of(new Pair<>("Zimmer: 7", "OK"))))
            throw new AssertionError("disputed");
        if (!memory.context(List.of()).isEmpty()) throw new AssertionError("reset");
        var fresh = new GodaiConversationMemory.Snapshot();
        var original = fresh.advance("Wir drehen in Hamburg und nehmen den Ton in Kiel auf.");
        var session = original;
        for (int i = 1; i <= 25; i++) session = session.advance("Nebenfrage " + i + "?");
        if (!"Hamburg".equals(session.answer("Wo drehen wir?"))) throw new AssertionError("recall");
        var dispute = session.advance("Drehort: Aachen");
        if (!dispute.answer("Wo drehen wir?").startsWith("Widersprüchliche") ||
            !dispute.filtered(List.of(new Pair<>("Drehort: Aachen", "OK"))).isEmpty()) throw new AssertionError("conflict");
        session = dispute.advance("Wir drehen jetzt in Wien.");
        if (!"Wien".equals(session.answer("Wo drehen wir?")) ||
            !"Kiel".equals(session.answer("Wo ist die Tonaufnahme?"))) throw new AssertionError("correction");
        for (int i = 0; i < 4; i++) session = session.advance("Pause");
        if (!"Kiel".equals(session.answer("Wo ist die Tonaufnahme?"))) throw new AssertionError("early eviction");
        session = session.advance("Pause");
        if (!"Unbekannt".equals(session.answer("Wo ist die Tonaufnahme?")) ||
            !"Wien".equals(session.answer("Wo drehen wir?")) ||
            !"Hamburg".equals(original.answer("Wo drehen wir?")) ||
            !"Unbekannt".equals(fresh.answer("Wo drehen wir?"))) throw new AssertionError("isolation");
        var book = fresh.advance("Der Verlag von Meteor ist Nord.").advance("Die Zentrale von Nord ist Bremen.")
                .advance("Der Autor von Meteor ist Sven.").advance("Die Farbe von Meteor ist Grün.");
        var query = "Wo ist die Zentrale des Verlags von Meteor?";
        var facts = book.contextual(List.of(), query, "Der Verlag von Meteor ist Nord");
        if (facts.size() != 4 || !facts.get(0).getFirst().equals("Die Zentrale von Nord ist Bremen")
                || !facts.get(3).getFirst().equals("Der Verlag von Meteor ist Nord")
                || book.advance("Sven wohnt in Rom.").contextual(List.of(), query).size() != 3
                || book.advance("Die Zentrale von Nord ist Kiel.").contextual(List.of(), query).size() != 3)
            throw new AssertionError("bounded related facts");
        var graph = fresh.advance("Die Mentorin von Mira ist Lea.").advance("Lea lebt in Bonn.");
        for (int i = 1; i <= 23; i++) graph = graph.advance("Welche Zahl ist " + i + "?");
        if (!"Bonn".equals(graph.answer("Wo lebt die Mentorin von Mira?"))) throw new AssertionError("path");
        graph = graph.advance("Lea wohnt jetzt in Wien.");
        var selected = graph.contextual(List.of(new Pair<>("Lea lebt in Bonn.", "München")), "Schreibe über Mira.");
        if (!selected.equals(List.of(new Pair<>("Lea wohnt jetzt in Wien", "OK"),
            new Pair<>("Die Mentorin von Mira ist Lea", "OK")))) throw new AssertionError("context");
        if (!graph.contextual(List.of(), "Schreibe über Mirabelle.").isEmpty() ||
            fresh.answer("Wo wohnt Lea?") != null) throw new AssertionError("isolation");
        for (int i = 0; i < 7; i++) graph = graph.advance("Pause");
        if (graph.answer("Wo lebt die Mentorin von Mira?") != null ||
            !"Wien".equals(graph.answer("Wo wohnt Lea?"))) throw new AssertionError("expiry");
        var semantic = fresh.advance("Mara wohnt in Basel.").advance("Der Arbeitsort von Mara ist Graz.");
        for (int i = 0; i < 27; i++) semantic = semantic.advance("Andere Frage?");
        if (!"Basel".equals(semantic.answer("Wo ist Mara daheim?")) ||
            !"Graz".equals(semantic.answer("Wo ist Mara tätig?"))) throw new AssertionError("semantic recall");
        semantic = semantic.advance("Mara wohnt nicht mehr in Basel.");
        if (!"Unbekannt".equals(semantic.answer("Wo ist Mara daheim?")) ||
            fresh.answer("Wo ist Mara tätig?") != null) throw new AssertionError("semantic isolation");
        System.out.println("Snapshot + Relations + Embeddings OK");
        if (failures != 0) System.exit(1);
    }
}
