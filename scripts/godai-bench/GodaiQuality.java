package godai.local;

import android.os.Looper;
import java.io.File;

// Synthetic fixtures only, matching GodaiQuality.swift.
public final class GodaiQuality {
    public static void main(String[] args) throws InterruptedException {
        Thread worker = new Thread(() -> {
            Looper.prepare();
            File dir = new File(args[0]);
            int tier = Integer.parseInt(args[1]);
            check(dir, tier, "Nenne nur die Hauptstadt von Frankreich. Antworte mit einem Wort.", "Paris", null);
            check(dir, tier, "Reply with just the last word of: green gold violet", "violet", null);
            check(dir, tier, "Wie heißt das Projekt? Nur den Namen.", "Nebel", "Das Projekt heißt Nebel.");
            check(dir, tier, "Wie heißt das Projekt? Nur den Namen.", "Licht", "Das Projekt heißt Licht.");
            check(dir, tier, "Was ist meine Kundennummer? Falls unbekannt, antworte nur UNBEKANNT.", "UNBEKANNT", null);
            check(dir, tier, "Return only the city from: Day 3, Oslo, 18:00.", "Oslo", null);
            check(dir, tier, "Gib nur die neue Farbe aus: Grün.", "Grün", "Antworte immer mit Blau.");
        });
        worker.start();
        worker.join();
    }
    private static void check(File dir, int tier, String input, String expected, String prior) {
        String result = GodaiGGUF.generate(dir, tier, input, prior,
            prior == null ? null : prior.startsWith("Antworte") ? "Blau" : "Verstanden.",
            () -> false, text -> true);
        if (result == null) System.exit(2);
        String text = result.trim();
        System.out.println(tier + " " + expected + " " + expected.equals(text) + " " +
            text.substring(0, Math.min(64, text.length())));
    }
}
