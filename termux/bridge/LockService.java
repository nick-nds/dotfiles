package local.termuxhome;

import android.accessibilityservice.AccessibilityService;
import android.app.KeyguardManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.hardware.biometrics.BiometricManager;
import android.hardware.biometrics.BiometricManager.Authenticators;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.util.Log;
import android.view.accessibility.AccessibilityEvent;

/**
 * Locks the screen the way the power button does, so that a fingerprint still unlocks it;
 * after a device admin's lock Android insists on the PIN. Without a configuration in the
 * manifest the service gets no events and cannot read the screen. It also tells Termux's
 * log when the phone was locked and unlocked, because Android keeps it running.
 */
public class LockService extends AccessibilityService {
    private static final long LOCK_DELAY_MS = 6000; // Android locks 5 s after a timeout
    private static LockService active;

    private final Handler handler = new Handler(Looper.getMainLooper());
    private LockLog log;

    private final BroadcastReceiver screen = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            handler.removeCallbacksAndMessages(null);
            if (Intent.ACTION_SCREEN_OFF.equals(intent.getAction())) {
                report(log.screenOff(isLocked(), SystemClock.elapsedRealtime()));
                handler.postDelayed(() -> report(log.lockedLater(isLocked())), LOCK_DELAY_MS);
            } else {
                report(log.lockedLater(true)); // the phone may have slept through the delay
                report(log.unlocked(lastUsed(Authenticators.BIOMETRIC_STRONG),
                        lastUsed(Authenticators.DEVICE_CREDENTIAL)));
            }
        }
    };

    /** False when the service is switched off in the Accessibility settings. */
    static boolean lock() {
        if (active == null) {
            return false;
        }
        active.log.lockRequested();
        return active.performGlobalAction(GLOBAL_ACTION_LOCK_SCREEN);
    }

    @Override
    protected void onServiceConnected() {
        log = new LockLog(isLocked());
        IntentFilter changes = new IntentFilter(Intent.ACTION_SCREEN_OFF);
        changes.addAction(Intent.ACTION_USER_PRESENT); // unlocked
        // Exported because the lock screen, an app of its own, sends USER_PRESENT. Android lets
        // no ordinary app send either of them.
        registerReceiver(screen, changes, RECEIVER_EXPORTED);
        active = this;
    }

    @Override
    public void onDestroy() {
        if (active != null) {
            active = null;
            unregisterReceiver(screen);
            handler.removeCallbacksAndMessages(null);
        }
        super.onDestroy();
    }

    private boolean isLocked() {
        return getSystemService(KeyguardManager.class).isKeyguardLocked();
    }

    private long lastUsed(int authenticator) {
        return getSystemService(BiometricManager.class).getLastAuthenticationTime(authenticator);
    }

    private void report(String line) {
        if (line == null) {
            return;
        }
        try {
            Termux.run(this, "phone " + line, "");
        } catch (RuntimeException failure) {
            // Locking must survive anything that goes wrong here
            Log.w("TermuxHome", "not logged: " + failure.getClass().getName());
        }
    }

    @Override
    public void onAccessibilityEvent(AccessibilityEvent event) {}

    @Override
    public void onInterrupt() {}
}
