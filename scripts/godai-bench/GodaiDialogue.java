package godai.local;

import android.os.Looper;
import java.io.File;
import java.nio.file.Files;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import org.json.JSONArray;
import org.json.JSONObject;

/** Run only with synthetic dialogue.json in a temporary emulator. */
public final class GodaiDialogue {
    public static void main(String[] args) throws Exception {
        File directory = new File(args[0]);
        int tier = Integer.parseInt(args[1]);
        JSONArray cases = new JSONArray(new String(Files.readAllBytes(new File(args[2]).toPath()), StandardCharsets.UTF_8));
        List<String> groups = Arrays.asList(args).subList(3, args.length);
        Thread worker = new Thread(() -> {
            Looper.prepare();
            List<String> turns = new ArrayList<>();
            try {
                for (int i = 0; i < cases.length(); i++) {
                    JSONObject item = cases.getJSONObject(i);
                    String group = item.getString("group");
                    if (!groups.isEmpty() && !groups.contains(group) && !groups.contains(Integer.toString(i))) continue;
                    String question = item.getString("question");
                    if (!group.equals("live")) {
                        turns.clear();
                        JSONArray history = item.optJSONArray("history");
                        if (history != null) for (int j = 0; j < history.length(); j++) {
                            turns.add(history.getJSONArray(j).getString(0));
                            turns.add(history.getJSONArray(j).getString(1));
                        }
                    }
                    String response = GodaiGGUF.dialogue(directory, tier, question, turns.toArray(new String[0]),
                        () -> false, text -> text.getBytes(StandardCharsets.UTF_8).length <= 120);
                    String value = response == null ? "" : response.trim();
                    if (group.equals("live") && !value.isEmpty()) {
                        if (turns.size() == 16) turns.subList(0, 2).clear();
                        turns.add(question);
                        turns.add(value);
                    } else turns.clear();
                    System.out.println(i + (item.getString("expected").equals(value) ? " OK " : " FAIL ") + JSONObject.quote(value));
                }
            } catch (Exception failure) { System.exit(2); }
        });
        worker.start();
        worker.join();
    }
}
