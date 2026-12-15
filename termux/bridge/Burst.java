package local.termuxhome;

/** Detects a number of events within a short time. */
public class Burst {
    private final long windowMs;
    private final long[] times;
    private int count;

    public Burst(int events, long windowMs) {
        this.windowMs = windowMs;
        times = new long[events];
    }

    /** Records an event; true when it completes a burst, after which counting restarts. */
    public boolean hit(long now) {
        times[count % times.length] = now;
        count++;
        if (count < times.length || now - times[count % times.length] > windowMs) {
            return false;
        }
        count = 0;
        return true;
    }
}
