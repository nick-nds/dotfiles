package local.termuxhome;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.graphics.Color;
import android.graphics.drawable.ColorDrawable;
import android.os.Bundle;
import android.provider.Settings;

/** Holds the Android home role and shows Termux, which cannot hold it itself. */
public class HomeActivity extends Activity {
    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        // Termux's background colour, so passing through here is not visible
        getWindow().setBackgroundDrawable(new ColorDrawable(Color.rgb(0x28, 0x28, 0x28)));
    }

    @Override
    protected void onResume() {
        super.onResume();
        Intent termux = new Intent(Intent.ACTION_MAIN)
                .setClassName("com.termux", "com.termux.app.TermuxActivity")
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_NO_ANIMATION);
        try {
            startActivity(termux);
        } catch (ActivityNotFoundException termuxMissing) {
            // Without this the phone would have no usable home screen
            startActivity(new Intent(Settings.ACTION_HOME_SETTINGS));
        }
    }
}
