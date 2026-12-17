package local.termuxhome;

/**
 * Works out what locked or unlocked the phone, which Android does not say. Every method
 * returns the line for the log, or null. Times are milliseconds since the phone started.
 */
public class LockLog {
    private boolean locked;
    private boolean requested;
    private boolean timedOut;
    private long lockedAt;

    public LockLog(boolean locked) {
        this.locked = locked;
    }

    /** The launcher asks for the lock that follows. */
    public void lockRequested() {
        requested = true;
    }

    /** The power button locks at once; after a timeout Android waits a few seconds. */
    public String screenOff(boolean nowLocked, long now) {
        if (locked) {
            return null;
        }
        lockedAt = now;
        timedOut = !nowLocked;
        if (timedOut) {
            return null;
        }
        locked = true;
        String line = requested ? "locked by double tap" : "locked by power button";
        requested = false;
        return line;
    }

    /** Call once Android has had the time to lock after a timeout. */
    public String lockedLater(boolean nowLocked) {
        boolean locks = timedOut && nowLocked;
        timedOut = false;
        if (!locks) {
            return null;
        }
        locked = true;
        return "locked, screen timed out";
    }

    /** Takes when each was last accepted, for whatever purpose. */
    public String unlocked(long fingerprint, long pattern) {
        locked = false;
        if (Math.max(fingerprint, pattern) < lockedAt) {
            return "unlocked";
        }
        return fingerprint > pattern ? "unlocked with fingerprint" : "unlocked with pattern";
    }
}
