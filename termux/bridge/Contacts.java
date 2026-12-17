package local.termuxhome;

import android.Manifest;
import android.content.Context;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.os.SystemClock;
import android.provider.ContactsContract.CommonDataKinds.Phone;
import android.provider.ContactsContract.Data;
import android.util.Log;

/**
 * Sends all contact numbers to Termux. Termux:API reports one number per contact and
 * does not know which ones are on WhatsApp.
 */
final class Contacts {
    private static final String WHATSAPP = "vnd.android.cursor.item/vnd.com.whatsapp.profile";
    private static final long INTERVAL_MS = 10 * 60 * 1000;
    private static long lastSync = -INTERVAL_MS;

    private Contacts() {}

    /** Call on the main thread; does nothing without permission or within the interval. */
    static void sync(Context context) {
        long now = SystemClock.elapsedRealtime();
        if (now - lastSync < INTERVAL_MS
                || context.checkSelfPermission(Manifest.permission.READ_CONTACTS)
                        != PackageManager.PERMISSION_GRANTED) {
            return;
        }
        lastSync = now;
        new Thread(() -> {
            try {
                // ponytail: one broadcast holds about 1 MB, several thousand contacts; split it beyond that
                Termux.run(context, "contacts", read(context));
            } catch (RuntimeException failure) {
                // The home screen must survive anything that goes wrong here
                Log.w("TermuxHome", "contacts not sent: " + failure.getClass().getName());
            }
        }).start();
    }

    /** One line per number: phone or wa, the number or WhatsApp id, the contact's name. */
    private static String read(Context context) {
        StringBuilder lines = new StringBuilder();
        String[] columns = {Data.MIMETYPE, Data.DATA1, Data.DISPLAY_NAME};
        try (Cursor rows = context.getContentResolver().query(Data.CONTENT_URI, columns,
                Data.MIMETYPE + " IN (?, ?)", new String[] {Phone.CONTENT_ITEM_TYPE, WHATSAPP}, null)) {
            while (rows != null && rows.moveToNext()) {
                lines.append(WHATSAPP.equals(rows.getString(0)) ? "wa" : "phone")
                        .append('\t').append(clean(rows.getString(1)))
                        .append('\t').append(clean(rows.getString(2))).append('\n');
            }
        }
        return lines.toString();
    }

    private static String clean(String text) {
        return text == null ? "" : text.replaceAll("\\s+", " ").trim();
    }
}
