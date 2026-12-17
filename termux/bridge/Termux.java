package local.termuxhome;

import android.content.Context;
import android.content.Intent;
import android.os.Bundle;

/** Runs ~/.termux/tasker/home in Termux, through the Termux:Tasker add-on. */
final class Termux {
    private Termux() {}

    static void run(Context context, String arguments, String input) {
        Bundle command = new Bundle();
        command.putString("com.termux.tasker.extra.EXECUTABLE", "home");
        command.putString("com.termux.execute.arguments", arguments);
        command.putBoolean("com.termux.tasker.extra.TERMINAL", false);
        command.putBoolean("com.termux.tasker.extra.WAIT_FOR_RESULT", false);
        command.putInt("com.termux.tasker.extra.VERSION_CODE", 1002);
        // The add-on validates the bundle, but takes the script and its input from the intent
        context.sendBroadcast(new Intent("com.twofortyfouram.locale.intent.action.FIRE_SETTING")
                .setClassName("com.termux.tasker", "com.termux.tasker.FireReceiver")
                .putExtras(command)
                .putExtra("com.termux.tasker.extra.STDIN", input)
                .putExtra("com.twofortyfouram.locale.intent.extra.BUNDLE", command));
    }
}
