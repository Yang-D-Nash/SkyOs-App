package godai.local;

import android.os.Looper;
import android.os.SystemClock;
import java.io.File;
import java.io.BufferedReader;
import java.io.FileReader;

public final class GodaiBench {
    public static void main(String[] args) throws Exception {
        Thread worker = new Thread(() -> run(new File(args[0]), Integer.parseInt(args[1]),
            args.length == 3 && args[2].equals("--prepare-chi")));
        worker.start();
        worker.join();
    }

    private static long peakKiB() {
        try (BufferedReader status = new BufferedReader(new FileReader("/proc/self/status"))) {
            for (String line; (line = status.readLine()) != null;) {
                if (line.startsWith("VmHWM:")) return Long.parseLong(line.replaceAll("[^0-9]", ""));
            }
        } catch (Exception ignored) { }
        return -1;
    }

    private static void run(File directory, int tier, boolean prepare) {
        Looper.prepare();
        if (prepare) {
            long start = SystemClock.elapsedRealtimeNanos();
            if (tier != 0 || !GodaiGGUF.prepareChi(directory, () -> false)) System.exit(3);
            System.out.println("prepare_ms " + (SystemClock.elapsedRealtimeNanos()-start)/1000000);
        }
        for (int run = 1; run <= 3; run++) {
            long[] first = {0};
            long start = SystemClock.elapsedRealtimeNanos();
            String result = GodaiGGUF.generate(directory, tier,
                "Nenne nur die Hauptstadt von Frankreich. Antworte mit einem Wort.",
                () -> false, text -> {
                    if (first[0] == 0 && !text.trim().isEmpty()) first[0] = SystemClock.elapsedRealtimeNanos();
                    return true;
                });
            long end = SystemClock.elapsedRealtimeNanos();
            boolean ok = result != null && result.trim().matches("Paris[.!]?");
            if (!ok && result != null) System.out.println("synthetic: " + result.substring(0, Math.min(100, result.length())));
            System.out.println("android," + tier + "," + run + "," +
                (first[0] == 0 ? 0 : (first[0]-start)/1000000) + "," + (end-start)/1000000 +
                "," + peakKiB() + "," + ok);
            if (result == null) System.exit(2);
        }
    }
}
