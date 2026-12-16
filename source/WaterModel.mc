import Toybox.Application;
import Toybox.Lang;
import Toybox.Time;

// Holds today's intake (ml), the undo history and the settings.
// Persisted with Application.Storage; resets on the first access of a new day.
(:background)
class WaterModel {
    private const KEY_DAY = "day";
    private const KEY_HISTORY = "history";

    private var _history as Array<Number> = [] as Array<Number>;

    function initialize() {
        load();
    }

    // --- settings (Application.Properties: editable on the watch and in Garmin Connect) ---

    function getSetting(id as String) as Number {
        var v = Application.Properties.getValue(id);
        return (v instanceof Number) ? v : 0;
    }

    function setSetting(id as String, value as Number) as Void {
        Application.Properties.setValue(id, value);
    }

    function getButtonAmounts() as Array<Number> {
        return [getSetting("amount1"), getSetting("amount2"),
                getSetting("amount3"), getSetting("amount4")] as Array<Number>;
    }

    function getDefaultAmount() as Number {
        return getSetting("defaultAmount");
    }

    function getGoal() as Number {
        return getSetting("goal");
    }

    // Reminder interval in minutes (Background temporal events: minimum 5).
    function getIntervalMinutes() as Number {
        var v = getSetting("intervalMin");
        return v >= 5 ? v : 60;
    }

    // Reminders are only sent from startHour (inclusive) to endHour (exclusive), local time.
    function getStartHour() as Number {
        return getSetting("startHour");
    }

    function getEndHour() as Number {
        return getSetting("endHour");
    }

    // --- intake ---

    function getTotal() as Number {
        var sum = 0;
        for (var i = 0; i < _history.size(); i++) {
            sum += _history[i];
        }
        return sum;
    }

    function getRemaining() as Number {
        var left = getGoal() - getTotal();
        return left > 0 ? left : 0;
    }

    function isActiveHour() as Boolean {
        var hour = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT).hour;
        return hour >= getStartHour() && hour < getEndHour();
    }

    function add(ml as Number) as Void {
        rollDayIfNeeded();
        _history.add(ml);
        save();
    }

    // Removes the most recent addition. Returns false when there is nothing to undo.
    function undo() as Boolean {
        rollDayIfNeeded();
        if (_history.size() == 0) {
            return false;
        }
        _history = _history.slice(0, _history.size() - 1) as Array<Number>;
        save();
        return true;
    }

    // --- persistence ---

    private function today() as Number {
        var info = Time.Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return info.year * 10000 + info.month * 100 + info.day;
    }

    private function load() as Void {
        var day = Application.Storage.getValue(KEY_DAY);
        var hist = Application.Storage.getValue(KEY_HISTORY);
        if (day == today() && hist instanceof Array) {
            _history = hist as Array<Number>;
        } else {
            _history = [] as Array<Number>;
            save();
        }
    }

    private function rollDayIfNeeded() as Void {
        if (Application.Storage.getValue(KEY_DAY) != today()) {
            _history = [] as Array<Number>;
        }
    }

    private function save() as Void {
        Application.Storage.setValue(KEY_DAY, today());
        Application.Storage.setValue(KEY_HISTORY, _history);
    }
}
