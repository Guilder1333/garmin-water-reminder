import Toybox.Background;
import Toybox.Lang;
import Toybox.Notifications;
import Toybox.System;
import Toybox.WatchUi;

// Runs in the background on every temporal event. Keep this small: the
// background process has very little memory.
(:background)
class ReminderDelegate extends System.ServiceDelegate {
    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
        var model = new WaterModel();
        if (model.isActiveHour() && model.getRemaining() > 0) {
            Notifications.showNotification(
                Rez.Strings.ReminderTitle,
                model.getRemaining() + " ml to go",
                {
                    :data => "reminder",
                    :actions => [
                        { :label => WatchUi.loadResource(Rez.Strings.ActionOpen) as String, :data => "open" },
                        { :label => WatchUi.loadResource(Rez.Strings.ActionSkip) as String, :data => "skip" }
                    ]
                }
            );
        }
        Background.exit(null);
    }
}
