package godai.local;

import android.os.Looper;
import android.os.ParcelFileDescriptor;
import android.os.SystemClock;
import android.system.Os;
import android.system.OsConstants;
import java.io.File;
import java.io.FileDescriptor;
import java.nio.ByteBuffer;
import java.nio.charset.CharacterCodingException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.function.BooleanSupplier;
import java.util.function.Predicate;

/** Kotlin-callable synchronous bridge. A worker owns each turn. No app context is retained. */
final class GodaiGGUF {
    private final BooleanSupplier stop;
    private final Predicate<String> preview;
    private String latest;
    private long last;
    private boolean incomplete;

    private GodaiGGUF(BooleanSupplier stop, Predicate<String> preview) {
        this.stop = stop;
        this.preview = preview;
    }

    static String generate(File directory, int tier, String prompt, BooleanSupplier stop, Predicate<String> preview) {
        return generate(directory, tier, prompt, null, null, stop, preview);
    }

    static String generate(File directory, int tier, String prompt, String previous, String reply,
                           BooleanSupplier stop, Predicate<String> preview) {
        if (prompt == null) return null;
        return dialogue(directory, tier, prompt, previous == null || reply == null
            ? new String[0] : new String[]{previous, reply}, stop, preview);
    }

    static String dialogue(File directory, int tier, String prompt, String[] turns,
                           BooleanSupplier stop, Predicate<String> preview) {
        if (prompt == null || turns.length > 16 || turns.length % 2 != 0) return null;
        return invoke(directory, tier, prompt, turns, stop, preview);
    }

    static boolean prepareChi(File directory, BooleanSupplier stop) {
        return invoke(directory, 0, null, new String[0], stop, text -> false) != null;
    }

    private static String invoke(File directory, int tier, String prompt, String[] turns,
                                 BooleanSupplier stop, Predicate<String> preview) {
        if (Looper.myLooper() == Looper.getMainLooper() || stop.getAsBoolean() ||
            (prompt != null && (prompt.trim().isEmpty() || prompt.trim().startsWith("#") || prompt.length() > 2048))) return null;
        byte[] bytes = prompt == null ? null : prompt.getBytes(StandardCharsets.UTF_8);
        byte[][] pairs = new byte[turns.length][];
        try {
            for (int i = 0; i < turns.length; i++) {
                pairs[i] = turns[i].getBytes(StandardCharsets.UTF_8);
            }
            if (bytes != null && bytes.length > 2048) return null;
            System.loadLibrary("godai_native");
            String name = filename(tier);
            if (name == null) return null;
            File file = new File(directory, name);
            FileDescriptor fd = Os.open(file.getAbsolutePath(), OsConstants.O_RDONLY |
                OsConstants.O_NOFOLLOW | OsConstants.O_CLOEXEC | OsConstants.O_NONBLOCK, 0);
            try (ParcelFileDescriptor handle = ParcelFileDescriptor.dup(fd)) {
                GodaiGGUF turn = new GodaiGGUF(stop, preview);
                int result = turn.answerDialogue(tier, handle.getFd(), bytes, pairs);
                if (prompt == null) return result == 0 ? "" : null;
                return result == 0 && !turn.incomplete && !turn.cancelled() ? turn.latest : null;
            } finally {
                Os.close(fd);
            }
        } catch (Exception | LinkageError ignored) {
            return null;
        } finally {
            if (bytes != null) Arrays.fill(bytes, (byte) 0);
            for (byte[] part : pairs) if (part != null) Arrays.fill(part, (byte) 0);
        }
    }

    private boolean cancelled() {
        return Thread.currentThread().isInterrupted() || stop.getAsBoolean();
    }

    private boolean verify(int fd, String pin) throws Exception {
        MessageDigest hash = MessageDigest.getInstance("SHA-256");
        try (ParcelFileDescriptor.AutoCloseInputStream input =
                 new ParcelFileDescriptor.AutoCloseInputStream(ParcelFileDescriptor.fromFd(fd))) {
            byte[] buffer = new byte[256 * 1024];
            for (int n; (n = input.read(buffer)) != -1;) {
                if (cancelled()) return false;
                hash.update(buffer, 0, n);
            }
        }
        byte[] expected = new byte[32];
        for (int i = 0; i < expected.length; ++i) {
            expected[i] = (byte) Integer.parseInt(pin.substring(i * 2, i * 2 + 2), 16);
        }
        return MessageDigest.isEqual(expected, hash.digest());
    }

    private boolean publish(byte[] utf8) {
        if (cancelled()) return false;
        try {
            latest = StandardCharsets.UTF_8.newDecoder().decode(ByteBuffer.wrap(utf8)).toString();
            incomplete = false;
        } catch (CharacterCodingException partial) {
            incomplete = true;
            return true;
        }
        long now = SystemClock.elapsedRealtime();
        if (last != 0 && now - last < 50) return true;
        last = now;
        return preview.test(latest);
    }

    private static native String filename(int tier);
    private native int answerDialogue(int tier, int fd, byte[] prompt, byte[][] turns);
}
