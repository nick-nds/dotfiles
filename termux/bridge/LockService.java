package local.termuxhome;

import android.accessibilityservice.AccessibilityService;
import android.view.accessibility.AccessibilityEvent;

/**
 * Locks the screen the way the power button does, so that a fingerprint still unlocks it;
 * after a device admin's lock Android insists on the PIN. Without a configuration in the
 * manifest the service gets no events and cannot read the screen.
 */
public class LockService extends AccessibilityService {
    private static LockService active;

    /** False when the service is switched off in the Accessibility settings. */
    static boolean lock() {
        return active != null && active.performGlobalAction(GLOBAL_ACTION_LOCK_SCREEN);
    }

    @Override
    protected void onServiceConnected() {
        active = this;
    }

    @Override
    public void onDestroy() {
        active = null;
        super.onDestroy();
    }

    @Override
    public void onAccessibilityEvent(AccessibilityEvent event) {}

    @Override
    public void onInterrupt() {}
}
