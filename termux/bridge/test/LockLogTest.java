import local.termuxhome.LockLog;

public class LockLogTest {
    public static void main(String[] args) {
        LockLog log = new LockLog(false);
        check("button", "locked by power button", log.screenOff(true, 1000));
        check("a look at the lock screen", null, log.screenOff(true, 2000));
        check("fingerprint", "unlocked with fingerprint", log.unlocked(3000, 500));

        log.lockRequested();
        check("double tap", "locked by double tap", log.screenOff(true, 4000));
        check("pattern", "unlocked with pattern", log.unlocked(3000, 5000));
        check("a tap counts once", "locked by power button", log.screenOff(true, 6000));
        check("neither, such as a trusted device", "unlocked", log.unlocked(3000, 5000));

        check("timeout, not locked yet", null, log.screenOff(false, 7000));
        check("touched in time", null, log.lockedLater(false));
        check("nothing left over", null, log.lockedLater(true));
        check("timeout again", null, log.screenOff(false, 8000));
        check("locks later", "locked, screen timed out", log.lockedLater(true));
        check("only once", null, log.lockedLater(true));
        check("unlocked after it", "unlocked with fingerprint", log.unlocked(9000, 5000));

        check("button after a timeout that did not lock", null, log.screenOff(false, 10000));
        check("is the button", "locked by power button", log.screenOff(true, 11000));
        check("started while locked", null, new LockLog(true).screenOff(true, 1));
        System.out.println("lock log ok");
    }

    static void check(String name, String expected, String actual) {
        if (!java.util.Objects.equals(expected, actual)) throw new AssertionError(name + ": " + actual);
    }
}
