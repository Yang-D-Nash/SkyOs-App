package godai.local;

import android.os.Looper;
import android.content.Context;
import java.util.List;
import java.util.function.BooleanSupplier;
import java.text.Normalizer;
import java.util.concurrent.atomic.AtomicBoolean;
import java.io.File;
import java.nio.charset.StandardCharsets;

/** Worker only. No cached conversation data or handles between requests. */
final class GodaiE5 implements AutoCloseable {
    private static final AtomicBoolean busy = new AtomicBoolean();

    static String preferred(Context context, String input, List<String> facts, BooleanSupplier active) {
        if (facts.size() < 2 || facts.size() > 4 || input.getBytes(StandardCharsets.UTF_8).length > 192
                || Looper.myLooper() == Looper.getMainLooper() || !busy.compareAndSet(false, true)) return null;
        try {
            File root = E5Files.prepare(context, active);
            if (root == null || !active.getAsBoolean()) return null;
            System.loadLibrary("godai_e5");
            try (GodaiE5 encoder = new GodaiE5(new File(root, "e5.bin"))) {
                return encoder.rank(new File(root, "e5.vocab"), input, facts, active);
            }
        } catch (java.io.IOException | UnsatisfiedLinkError unavailable) {
            return null;
        } finally { busy.set(false); }
    }

    String rank(File vocab, String input, List<String> facts, BooleanSupplier active) {
        byte[] path = vocab.getAbsolutePath().getBytes(StandardCharsets.UTF_8);
        float[] query = null;
        float best = -2, second = -2;
        String selection = null;
        for (int i = -1; i < facts.size(); i++) {
            if (!active.getAsBoolean()) return null;
            String text = Normalizer.normalize(i < 0 ? input : facts.get(i), Normalizer.Form.NFKC)
                    .replaceAll("[\\p{Z}\\s]+", " ").trim();
            if (text.isEmpty() || text.contains("▁") || text.contains("<") || text.indexOf(0) >= 0) return null;
            String line = (i < 0 ? "query: " : "passage: ") + text;
            float[] vector = encode(tokenize(path, line.getBytes(StandardCharsets.UTF_8)));
            if (vector == null) return null;
            if (i < 0) { query = vector; continue; }
            float score = 0;
            for (int j = 0; j < vector.length; j++) score += vector[j] * query[j];
            if (score > best) { second = best; best = score; selection = facts.get(i); }
            else second = Math.max(second, score);
        }
        return active.getAsBoolean() && best >= .85f && best - second >= .015f ? selection : null;
    }

    private static native int[] tokenize(byte[] vocab, byte[] input);
    private final File verifiedFile;
    private long model;
    private boolean running;
    private boolean closed;

    GodaiE5(File verifiedFile) {
        this.verifiedFile = verifiedFile;
    }

    float[] encode(int[] ids) {
        if (ids == null || ids.length < 3 || ids.length > 128)
            return null;
        synchronized (this) {
            if (closed || running) return null;
            if (model == 0) {
                try {
                    System.loadLibrary("godai_e5");
                    model = openModel(verifiedFile.getAbsolutePath().getBytes(StandardCharsets.UTF_8));
                } catch (UnsatisfiedLinkError unavailable) {
                    return null;
                }
            }
            if (model == 0) return null;
            running = true;
        }
        try {
            float[] result = runModel(model, ids);
            synchronized (this) {
                return closed ? null : result;
            }
        } finally {
            synchronized (this) {
                running = false;
                if (closed) release();
            }
        }
    }

    private void release() {
        if (model != 0) closeModel(model);
        model = 0;
    }

    @Override public synchronized void close() {
        closed = true;
        if (running) cancelModel(model);
        else release();
    }

    private static native long openModel(byte[] path);
    private static native float[] runModel(long handle, int[] ids);
    private static native void cancelModel(long handle);
    private static native void closeModel(long handle);
}
