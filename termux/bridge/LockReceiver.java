package local.termuxhome;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.widget.Toast;

/** Termux's request to lock the screen; the manifest lets nobody else send it. */
public class LockReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context context, Intent intent) {
        if (!LockService.lock()) {
            Toast.makeText(context, "Switch on \"Lock screen\" in Accessibility settings",
                    Toast.LENGTH_LONG).show();
        }
    }
}
