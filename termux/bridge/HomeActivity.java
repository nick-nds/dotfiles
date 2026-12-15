package local.termuxhome;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.os.SystemClock;
import android.provider.Settings;
import android.widget.Toast;

/**
 * Holds the Android home role and shows Termux, which cannot hold it itself.
 * Three quick Home presses switch to the stock launcher and back. This is the way
 * out when Termux hangs or crashes, so it must work without any help from Termux.
 */
public class HomeActivity extends Activity {
    private static final String FALLBACK = "fallback";

    private final Burst homePresses = new Burst(3, 3000);
    private boolean homePressed;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        // Termux's background colour, so passing through here is not visible
        getWindow().setBackgroundDrawable(new ColorDrawable(Color.rgb(0x28, 0x28, 0x28)));
        homePressed = true;
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        homePressed = true;
    }

    @Override
    protected void onResume() {
        super.onResume();
        SharedPreferences settings = getPreferences(MODE_PRIVATE);
        boolean fallback = settings.getBoolean(FALLBACK, false);

        // Resuming without a Home press means the launcher on top was closed
        boolean toggled = homePressed && homePresses.hit(SystemClock.elapsedRealtime());
        homePressed = false;
        if (toggled) {
            fallback = !fallback;
            settings.edit().putBoolean(FALLBACK, fallback).apply();
            Toast.makeText(this, fallback
                    ? "Default launcher. Press Home 3 times for Termux."
                    : "Termux launcher", Toast.LENGTH_LONG).show();
        }

        if (fallback) {
            show("com.android.launcher3", "com.android.launcher3.uioverrides.QuickstepLauncher");
        } else {
            show("com.termux", "com.termux.app.TermuxActivity");
        }
        Contacts.sync(getApplicationContext());
    }

    private void show(String appPackage, String activity) {
        Intent launcher = new Intent(Intent.ACTION_MAIN)
                .setClassName(appPackage, activity)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_NO_ANIMATION);
        try {
            startActivity(launcher);
        } catch (ActivityNotFoundException | SecurityException unavailable) {
            // Without this the phone would have no usable home screen
            startActivity(new Intent(Settings.ACTION_HOME_SETTINGS));
        }
    }
}
