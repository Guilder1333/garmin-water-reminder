import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Round-screen layout (fractions of the screen size), kept inside the circle:
//   progress arc around the edge
//   "750 / 2000 ml" near the top
//   2x2 grid of touch buttons in the middle
class WaterView extends WatchUi.View {
    private var _model as WaterModel;

    function initialize(model as WaterModel) {
        View.initialize();
        _model = model;
    }

    // Rectangle [x, y, w, h] of button i (0..3), row-major.
    static function buttonRect(i as Number, w as Number, h as Number) as Array<Number> {
        var bw = (w * 0.29).toNumber();
        var bh = (h * 0.19).toNumber();
        var gap = (w * 0.02).toNumber();
        var left = w / 2 - bw - gap / 2;
        var top = (h * 0.36).toNumber();
        var col = i % 2;
        var row = i / 2;
        return [left + col * (bw + gap), top + row * (bh + gap), bw, bh] as Array<Number>;
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        drawProgress(dc, cx, cy, w);

        var total = _model.getTotal();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (h * 0.20).toNumber(), Graphics.FONT_SMALL,
            total + " / " + _model.getGoal() + " ml",
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var amounts = _model.getButtonAmounts();
        for (var i = 0; i < 4; i++) {
            var r = buttonRect(i, w, h);
            dc.setColor(Graphics.COLOR_DK_BLUE, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(r[0], r[1], r[2], r[3], 10);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(r[0] + r[2] / 2, r[1] + r[3] / 2, Graphics.FONT_XTINY,
                "+" + amounts[i],
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    private function drawProgress(dc as Dc, cx as Number, cy as Number, w as Number) as Void {
        var pen = 8;
        var radius = w / 2 - pen / 2;
        dc.setPenWidth(pen);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, radius);

        var goal = _model.getGoal();
        var frac = goal > 0 ? _model.getTotal().toFloat() / goal : 0.0;
        if (frac <= 0.0) {
            return;
        }
        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
        if (frac >= 1.0) {
            dc.drawCircle(cx, cy, radius);
        } else {
            // start at 12 o'clock (90 deg), sweep clockwise
            var end = 90 - (360 * frac).toNumber();
            dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, 90, end);
        }
    }
}
