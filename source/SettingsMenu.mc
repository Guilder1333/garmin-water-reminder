import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Menu2 list of settings; selecting one opens a number picker.
class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _model as WaterModel;

    function initialize(model as WaterModel) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var defs = SettingsDefs.all();
        for (var i = 0; i < defs.size(); i++) {
            var d = defs[i];
            if (d[:id].equals(item.getId())) {
                var factory = new NumberFactory(d[:min] as Number, d[:max] as Number,
                    d[:step] as Number);
                var current = _model.getSetting(d[:id] as String);
                var index = (current - (d[:min] as Number)) / (d[:step] as Number);
                if (index < 0) { index = 0; }
                if (index >= factory.getSize()) { index = factory.getSize() - 1; }
                var picker = new WatchUi.Picker({
                    :title => new WatchUi.Text({
                        :text => WatchUi.loadResource(d[:title]) as String,
                        :color => Graphics.COLOR_WHITE,
                        :font => Graphics.FONT_XTINY,
                        :locX => WatchUi.LAYOUT_HALIGN_CENTER,
                        :locY => WatchUi.LAYOUT_VALIGN_BOTTOM }),
                    :pattern => [factory],
                    :defaults => [index]
                });
                WatchUi.pushView(picker, new SettingPickerDelegate(_model, d, item), WatchUi.SLIDE_LEFT);
                return;
            }
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class SettingPickerDelegate extends WatchUi.PickerDelegate {
    private var _model as WaterModel;
    private var _def as Dictionary;
    private var _item as WatchUi.MenuItem;

    function initialize(model as WaterModel, def as Dictionary, item as WatchUi.MenuItem) {
        PickerDelegate.initialize();
        _model = model;
        _def = def;
        _item = item;
    }

    function onAccept(values as Array) as Boolean {
        var value = values[0] as Number;
        _model.setSetting(_def[:id] as String, value);
        _item.setSubLabel(value + (_def[:unit] as String));
        // The interval may have changed: re-register the background timer.
        (Application.getApp() as WaterReminderApp).applySettings();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onCancel() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}

class NumberFactory extends WatchUi.PickerFactory {
    private var _start as Number;
    private var _stop as Number;
    private var _step as Number;

    function initialize(start as Number, stop as Number, step as Number) {
        PickerFactory.initialize();
        _start = start;
        _stop = stop;
        _step = step;
    }

    function getSize() as Number {
        return (_stop - _start) / _step + 1;
    }

    function getValue(index as Number) as Object? {
        return _start + index * _step;
    }

    function getDrawable(index as Number, selected as Boolean) as WatchUi.Drawable? {
        return new WatchUi.Text({
            :text => (_start + index * _step).toString(),   // number only: the picker column is narrow
            :color => Graphics.COLOR_WHITE,
            :font => Graphics.FONT_SMALL,
            :locX => WatchUi.LAYOUT_HALIGN_CENTER,
            :locY => WatchUi.LAYOUT_VALIGN_CENTER });
    }
}
