import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class WaterDelegate extends WatchUi.InputDelegate {
    // Taps/keys right after launch are ignored: when the app is opened from the
    // reminder prompt, the same touch can land on a button and add water by accident.
    private const IGNORE_INPUT_MS = 1000;

    private var _model as WaterModel;
    private var _startedAt as Number;

    function initialize(model as WaterModel) {
        InputDelegate.initialize();
        _model = model;
        _startedAt = System.getTimer();
    }

    private function justLaunched() as Boolean {
        return System.getTimer() - _startedAt < IGNORE_INPUT_MS;
    }

    function onKey(evt as KeyEvent) as Boolean {
        var key = evt.getKey();
        if (justLaunched() && key != WatchUi.KEY_ESC) {
            return true;
        }
        if (key == WatchUi.KEY_ENTER) {            // START: add default amount
            addAmount(_model.getDefaultAmount());
            return true;
        } else if (key == WatchUi.KEY_DOWN) {      // DOWN: undo last addition
            if (_model.undo()) {
                buzz();
            }
            WatchUi.requestUpdate();
            return true;
        } else if (key == WatchUi.KEY_UP || key == WatchUi.KEY_MENU) {
            openSettings();
            return true;
        }
        return false; // BACK etc: default handling (exit)
    }

    function onTap(evt as ClickEvent) as Boolean {
        if (justLaunched()) {
            return true;
        }
        var xy = evt.getCoordinates();
        var ds = System.getDeviceSettings();
        var amounts = _model.getButtonAmounts();
        for (var i = 0; i < 4; i++) {
            var r = WaterView.buttonRect(i, ds.screenWidth, ds.screenHeight);
            if (xy[0] >= r[0] && xy[0] < r[0] + r[2] && xy[1] >= r[1] && xy[1] < r[1] + r[3]) {
                addAmount(amounts[i]);
                return true;
            }
        }
        return false;
    }

    private function openSettings() as Void {
        var menu = new WatchUi.Menu2({ :title => WatchUi.loadResource(Rez.Strings.Settings) as String });
        var defs = SettingsDefs.all();
        for (var i = 0; i < defs.size(); i++) {
            var d = defs[i];
            menu.addItem(new WatchUi.MenuItem(WatchUi.loadResource(d[:title]) as String,
                _model.getSetting(d[:id] as String) + (d[:unit] as String), d[:id], {}));
        }
        WatchUi.pushView(menu, new SettingsMenuDelegate(_model), WatchUi.SLIDE_UP);
    }

    private function addAmount(ml as Number) as Void {
        _model.add(ml);
        buzz();
        WatchUi.requestUpdate();
    }

    private function buzz() as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 80)] as Array<Attention.VibeProfile>);
        }
    }
}
