import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;

// Port of the Amazfit Stratos face "Tactic Pixel 2" (320x320) to fenix 6 Pro (260x260).
// All coordinates below are the ORIGINAL Stratos coordinates; X() scales them.
class TacticPixelView extends WatchUi.WatchFace {

    private var _bg as WatchUi.BitmapResource?;
    private var _glyphs as Dictionary<Char, Array<Number> >;
    private var _w as Number = 260;
    private var _awake as Boolean = true;

    // Small dot-matrix font: 2px dots, 1px gap, 16px per character
    private const SC = 2;
    private const SG = 1;
    private const SADV = 16;

    // Step-progress stripes (top) and battery stripes (bottom): [y, x0, x1]
    private const TOP = [[14,135,184],[19,120,199],[24,110,209],[29,100,219],[34,90,229],[39,82,237],[44,75,244],[49,70,249]];
    private const BOT = [[304,135,184],[299,120,199],[294,110,209],[289,100,219],[284,90,229],[279,82,237],[274,75,244],[269,70,249]];
    private const WEEK_BLOCKS = [0,19,40,59,79,100,119];
    private const DOW = ["SUN","MON","TUE","WED","THU","FRI","SAT"];

    function initialize() {
        WatchFace.initialize();
        // 5x5 glyphs taken from the original PNG digits: [width, row0..row4], bit = dot
        _glyphs = {
            '0' => [5, 31, 19, 21, 25, 31],
            '1' => [5, 12, 4, 4, 4, 14],
            '2' => [5, 31, 1, 31, 16, 31],
            '3' => [5, 31, 1, 15, 1, 31],
            '4' => [5, 17, 17, 31, 1, 1],
            '5' => [5, 31, 16, 30, 1, 30],
            '6' => [5, 31, 16, 31, 17, 31],
            '7' => [5, 31, 17, 1, 1, 1],
            '8' => [5, 31, 17, 31, 17, 31],
            '9' => [5, 31, 17, 31, 1, 31],
            'S' => [5, 31, 16, 31, 1, 31],
            'U' => [5, 17, 17, 17, 17, 14],
            'N' => [5, 17, 25, 21, 19, 17],
            'M' => [5, 17, 27, 21, 21, 17],
            'O' => [5, 31, 17, 17, 17, 31],
            'T' => [5, 31, 4, 4, 4, 4],
            'E' => [5, 31, 16, 30, 16, 31],
            'W' => [5, 21, 21, 21, 21, 10],
            'D' => [5, 30, 17, 17, 17, 30],
            'H' => [5, 17, 17, 31, 17, 17],
            'F' => [5, 31, 16, 30, 16, 16],
            'R' => [5, 31, 17, 31, 18, 17],
            'I' => [3, 7, 2, 2, 2, 7],
            'A' => [5, 31, 17, 31, 17, 17],
            '/' => [5, 1, 2, 4, 8, 16],
            '-' => [5, 0, 0, 14, 0, 0],
            '.' => [1, 0, 0, 0, 0, 1],
            ' ' => [2, 0, 0, 0, 0, 0],
            '*' => [3, 7, 5, 7, 0, 0],
            '%' => [5, 25, 26, 4, 11, 19]
        } as Dictionary<Char, Array<Number> >;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _w = dc.getWidth();
        _bg = WatchUi.loadResource(Rez.Drawables.Background) as WatchUi.BitmapResource;
    }

    private function X(v as Number) as Number {
        return ((v * _w) / 320.0 + 0.5).toNumber();
    }

    // ---------- dot-matrix text ----------
    private function charAdv(w as Number, cell as Number, gap as Number, adv as Number) as Number {
        if (w == 5) { return adv; }
        return w * (cell + gap) - gap + (adv - (5 * (cell + gap) - gap));
    }

    private function textWidth(chars as Array<Char>, cell as Number, gap as Number, adv as Number) as Number {
        var n = 0;
        for (var i = 0; i < chars.size(); i++) {
            var g = _glyphs[chars[i]];
            var w = (g == null) ? 5 : g[0];
            n += (i == chars.size() - 1) ? (w * (cell + gap) - gap) : charAdv(w, cell, gap, adv);
        }
        return n;
    }

    // align: 0 = left, 1 = right, 2 = center
    private function drawDots(dc as Graphics.Dc, str as String, x as Number, y as Number, align as Number,
                              cell as Number, gap as Number, adv as Number) as Void {
        var chars = str.toCharArray();
        if (align == 1) { x -= textWidth(chars, cell, gap, adv); }
        else if (align == 2) { x -= textWidth(chars, cell, gap, adv) / 2; }
        var p = cell + gap;
        for (var i = 0; i < chars.size(); i++) {
            var g = _glyphs[chars[i]];
            if (g == null) { x += adv; continue; }
            var w = g[0];
            for (var r = 0; r < 5; r++) {
                var bits = g[r + 1];
                if (bits == 0) { continue; }
                for (var c = 0; c < w; c++) {
                    if (((bits >> (w - 1 - c)) & 1) == 1) {
                        dc.fillRectangle(x + c * p, y + r * p, cell, cell);
                    }
                }
            }
            x += charAdv(w, cell, gap, adv);
        }
    }

    private function small(dc as Graphics.Dc, str as String, x as Number, y as Number, align as Number) as Void {
        var adv = (_w >= 280) ? 17 : SADV;
        drawDots(dc, str, X(x), X(y), align, SC, SG, adv);
    }

    // ---------- main draw ----------
    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        if (_bg != null) { dc.drawBitmap(0, 0, _bg); }

        var act = ActivityMonitor.getInfo();
        var stats = System.getSystemStats();
        var settings = System.getDeviceSettings();
        var metric = settings.distanceUnits == System.UNIT_METRIC;

        // --- step progress: top stripes ---
        var steps = (act.steps != null) ? act.steps as Number : 0;
        var goal = (act.stepGoal != null) ? act.stepGoal as Number : 0;
        var lit = 0;
        if (goal > 0) { lit = (steps * 8 + goal - 1) / goal; if (lit > 8) { lit = 8; } }
        drawStripes(dc, TOP, lit);

        // --- battery: bottom stripes ---
        var bat = (stats.battery + 0.5).toNumber();
        var blit = (bat * 8 + 99) / 100; if (blit > 8) { blit = 8; }
        drawStripes(dc, BOT, blit);

        // --- time ---
        var clock = System.getClockTime();
        var hour = clock.hour;
        if (!settings.is24Hour) { hour = hour % 12; if (hour == 0) { hour = 12; } }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var bc = ((7 * _w) / 320.0 + 0.5).toNumber();   // 6 px dots on 260/280
        var bgap = (_w >= 280) ? 2 : 1;
        drawDots(dc, hour.format("%02d"), X(56), X(146), 0, bc, bgap, X(108) - X(56));
        drawDots(dc, clock.min.format("%02d"), X(171), X(146), 0, bc, bgap, X(223) - X(171));
        var cx = _w / 2 - 3;
        dc.fillRectangle(cx, X(154) + 1, 6, 6);
        dc.fillRectangle(cx, X(171) + 1, 6, 6);
        if (_awake) {
            small(dc, clock.sec.format("%02d"), 273, 160, 0);
        }

        // --- date ---
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var month = info.month as Number;
        var dow = info.day_of_week as Number;               // 1 = Sunday
        small(dc, month.format("%02d") + "/" + (info.day as Number).format("%02d"), 128, 83, 2);
        small(dc, DOW[dow - 1] as String, 190, 83, 0);

        // week blocks: Monday = 1 block ... Sunday = 7
        var wd = (dow == 1) ? 7 : dow - 1;
        var bw = X(16);
        for (var i = 0; i < 7; i++) {
            dc.setColor(i < wd ? Graphics.COLOR_WHITE : Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(X(93 + WEEK_BLOCKS[i]), X(114), bw, 6);
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        // --- weather (WT) ---
        small(dc, getTemperature(settings), 80, 108, 1);

        // --- heart rate (HR) ---
        small(dc, getHeartRate(), 288, 109, 1);

        // --- distance (DIS) ---
        var dist = (act.distance != null) ? act.distance as Number : 0;   // cm
        var d = metric ? dist / 100000.0 : dist / 160934.4;
        small(dc, d.format("%.1f"), 73, 213, 0);

        // --- steps, battery (PW), calories (CKL) ---
        small(dc, steps.toString(), 190, 213, 0);
        small(dc, bat.toString(), 95, 243, 0);
        var cal = (act.calories != null) ? act.calories as Number : 0;
        small(dc, cal.toString(), 180, 243, 0);
    }

    private function drawStripes(dc as Graphics.Dc, rows as Array<Array<Number> >, lit as Number) as Void {
        for (var i = 0; i < rows.size(); i++) {
            var r = rows[i] as Array<Number>;
            dc.setColor(i < lit ? Graphics.COLOR_WHITE : Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            var x0 = X(r[1]);
            dc.fillRectangle(x0, X(r[0]), X(r[2]) - x0 + 1, 2);
        }
    }

    private function getHeartRate() as String {
        var hr = null;
        var ai = Activity.getActivityInfo();
        if (ai != null && ai.currentHeartRate != null) { hr = ai.currentHeartRate; }
        if (hr == null && ActivityMonitor has :getHeartRateHistory) {
            var it = ActivityMonitor.getHeartRateHistory(1, true);
            var s = it.next();
            if (s != null && s.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) { hr = s.heartRate; }
        }
        return (hr == null) ? "--" : hr.toString();
    }

    private function getTemperature(settings as System.DeviceSettings) as String {
        if (Toybox has :Weather) {
            var cc = Toybox.Weather.getCurrentConditions();
            if (cc != null && cc.temperature != null) {
                var t = cc.temperature as Numeric;                 // Celsius
                if (settings.temperatureUnits == System.UNIT_STATUTE) { t = t * 9 / 5.0 + 32; }
                return t.toNumber().toString() + "*";            // '*' = degree glyph
            }
        }
        return "--*";
    }

    function onExitSleep() as Void { _awake = true;  WatchUi.requestUpdate(); }
    function onEnterSleep() as Void { _awake = false; WatchUi.requestUpdate(); }
}
