import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.Notifications;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
class WaterReminderApp extends Application.AppBase {
    private var _model as WaterModel;

    function initialize() {
        AppBase.initialize();
        _model = new WaterModel();
    }

    function onStart(state as Dictionary?) as Void {
        applySettings();
    }

    // (Re)register the periodic reminder; minimum interval is 5 minutes.
    function applySettings() as Void {
        Background.registerForTemporalEvent(new Time.Duration(_model.getIntervalMinutes() * 60));
    }

    // Called when settings are changed in Garmin Connect.
    function onSettingsChanged() as Void {
        applySettings();
        WatchUi.requestUpdate();
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new ReminderDelegate()] as [System.ServiceDelegate];
    }

    // Called when the user picks an action on the reminder notification.
    // "open" just shows the app (nothing is added); "skip" closes it again.
    function onNotificationMessage(message as Notifications.NotificationMessage) as Void {
        if ("skip".equals(message.action)) {
            System.exit();
        }
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        Notifications.registerForNotificationMessages(method(:onNotificationMessage));
        return [new WaterView(_model), new WaterDelegate(_model)];
    }
}
