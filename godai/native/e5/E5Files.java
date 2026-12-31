package godai.local;

import android.content.Context;
import java.io.*;
import java.util.function.BooleanSupplier;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/** Extract only packaged assets into private, disposable storage. Caller serializes access. */
final class E5Files {
    private static File verified;

    static File prepare(Context app, BooleanSupplier active) throws IOException {
        File root = new File(app.getCacheDir(), "godai-e5-v1");
        if (root.equals(verified) && new File(root, "e5.bin").length() == 102992320
                && new File(root, "e5.vocab").length() == 5581286) return root;
        verified = null;
        if (!stage(app, root, "e5.vocab", 5581286,
                "f91322dc694b29c9662fffbda20f3a16d0452904de8c6cba5d80ad21608ed577", active)
            || !stage(app, root, "e5.bin", 102992320,
                "dfb12f0c7e1533b3cd0bdfc36af779d200fafeb5d5f6af8c65ec6aa82d18c0a9", active)) return null;
        verified = root;
        return root;
    }

    private static boolean stage(Context app, File root, String name, int size, String pin,
                                 BooleanSupplier active) throws IOException {
        File target = new File(root, name);
        if (target.length() == size) {
            try (InputStream source = new FileInputStream(target)) {
                if (verify(source, null, size, pin, active)) return true;
            }
        }
        if (!active.getAsBoolean()) return false;
        try (InputStream source = app.getAssets().open("GodaiE5/" + name)) {
            if (!root.isDirectory() && !root.mkdirs()) return false;
            File temp = File.createTempFile("e5-", ".part", root);
            try {
                try (OutputStream out = new FileOutputStream(temp)) {
                    if (!verify(source, out, size, pin, active)) return false;
                }
                return temp.setReadOnly() && temp.renameTo(target);
            } finally { if (temp.exists()) temp.delete(); }
        }
    }

    private static boolean verify(InputStream in, OutputStream out, int size, String pin,
                                  BooleanSupplier active) throws IOException {
        MessageDigest sha;
        try { sha = MessageDigest.getInstance("SHA-256"); }
        catch (NoSuchAlgorithmException unavailable) { return false; }
        byte[] buffer = new byte[65536];
        int n, total = 0;
        while ((n = in.read(buffer)) != -1) {
            total += n;
            if (total > size || !active.getAsBoolean()) return false;
            sha.update(buffer, 0, n);
            if (out != null) out.write(buffer, 0, n);
        }
        StringBuilder actual = new StringBuilder();
        for (byte b : sha.digest()) actual.append(String.format(java.util.Locale.ROOT, "%02x", b));
        return total == size && pin.contentEquals(actual);
    }
}
