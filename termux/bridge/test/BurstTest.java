import local.termuxhome.Burst;

public class BurstTest {
    public static void main(String[] args) {
        Burst burst = new Burst(3, 3000);
        check("first", !burst.hit(1000));
        check("second", !burst.hit(1800));
        check("third in time fires", burst.hit(2600));
        check("starts over after firing", !burst.hit(2700));

        Burst slow = new Burst(3, 3000);
        slow.hit(0);
        slow.hit(2000);
        check("third too late does not fire", !slow.hit(3001));
        check("old hits expire, recent ones count", slow.hit(4000));
        System.out.println("bridge ok");
    }

    static void check(String name, boolean passed) {
        if (!passed) throw new AssertionError(name);
    }
}
