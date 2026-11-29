import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.UserProfile;
import Toybox.WatchUi;
import Toybox.Weather;

// Tactic Pixel 2 — Customizable Watchface for Garmin fenix 6X Pro Solar (280x280) & fenix 6 Pro (260x260)
// All layout coordinates use a 320x320 virtual grid scaled via X().
class TacticPixelView extends WatchUi.WatchFace {

    private var _glyphs as Dictionary<Char, Array<Number> >;
    private var _micro as Dictionary<Char, Array<Number> >;
    private var _w as Number = 280;
    private var _awake as Boolean = true;

    // Configurable settings
    private var _bgColor as Number = 0x000000;
    private var _fgColor as Number = 0xFFFFFF;
    private var _accentColor as Number = 0xFFFFFF;
    private var _dimColor as Number = 0x555555;
    private var _dateFormat as Number = 0;      // 0: MM/DD, 1: DD/MM, 2: DD.MM, 3: YY/MM/DD
    private var _pressureUnit as Number = 0;    // 0: hPa, 1: mmHg
    private var _slots as Array<Number> = [0, 1, 2, 3, 4, 5];

    // Small dot-matrix font: 2px dots, 1px gap
    private const SC = 2;
    private const SG = 1;
    private const SADV = 16;

    // Step-progress stripes (top) and battery stripes (bottom): [y, x0, x1]
    private const TOP = [[14,135,184],[19,120,199],[24,110,209],[29,100,219],[34,90,229],[39,82,237],[44,75,244],[49,70,249]];
    private const BOT = [[304,135,184],[299,120,199],[294,110,209],[289,100,219],[284,90,229],[279,82,237],[274,75,244],[269,70,249]];
    private const DOW = ["SUN","MON","TUE","WED","THU","FRI","SAT"];

    function initialize() {
        WatchFace.initialize();

        // 5x5 dot-matrix glyphs: [width, row0..row4], bit = dot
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
            ':' => [1, 0, 1, 0, 1, 0],
            ' ' => [2, 0, 0, 0, 0, 0],
            '*' => [3, 7, 5, 7, 0, 0],
            '%' => [5, 25, 26, 4, 11, 19]
        } as Dictionary<Char, Array<Number> >;

        // 3x5 micro pixel font for crisp badges and header labels: [width, row0..row4]
        _micro = {
            '0' => [3, 7, 5, 5, 5, 7],
            '1' => [3, 2, 6, 2, 2, 7],
            '2' => [3, 7, 1, 7, 4, 7],
            '4' => [3, 5, 5, 7, 1, 1],
            'A' => [3, 2, 5, 7, 5, 5],
            'B' => [3, 6, 5, 6, 5, 6],
            'C' => [3, 7, 4, 4, 4, 7],
            'D' => [3, 6, 5, 5, 5, 6],
            'E' => [3, 7, 4, 6, 4, 7],
            'F' => [3, 7, 4, 6, 4, 4],
            'H' => [3, 5, 5, 7, 5, 5],
            'I' => [3, 7, 2, 2, 2, 7],
            'K' => [3, 5, 5, 6, 5, 5],
            'L' => [3, 4, 4, 4, 4, 7],
            'M' => [5, 17, 27, 21, 17, 17],
            'N' => [4, 9, 13, 11, 9, 9],
            'O' => [3, 7, 5, 5, 5, 7],
            'P' => [3, 7, 5, 7, 4, 4],
            'R' => [3, 6, 5, 6, 5, 5],
            'S' => [3, 7, 4, 7, 1, 7],
            'T' => [3, 7, 2, 2, 2, 2],
            'U' => [3, 5, 5, 5, 5, 7],
            'V' => [3, 5, 5, 5, 5, 2],
            'W' => [5, 17, 17, 21, 27, 17],
            'Y' => [3, 5, 5, 2, 2, 2],
            '/' => [3, 1, 1, 2, 4, 4],
            ' ' => [2, 0, 0, 0, 0, 0]
        } as Dictionary<Char, Array<Number> >;

        loadSettings();
    }

    function loadSettings() as Void {
        _bgColor = getPropNum("BgColor", 0x000000);
        _fgColor = getPropNum("FgColor", 0xFFFFFF);
        _accentColor = getPropNum("AccentColor", 0xFFFFFF);
        if (_fgColor == _bgColor) {
            _fgColor = (_bgColor == 0xFFFFFF) ? 0x000000 : 0xFFFFFF;
        }
        if (_accentColor == _bgColor) {
            _accentColor = _fgColor;
        }
        _dimColor = (_bgColor == 0xFFFFFF) ? 0xAAAAAA : 0x555555;
        _dateFormat = getPropNum("DateFormat", 0);
        _pressureUnit = getPropNum("PressureUnit", 0);
        _slots = [
            getPropNum("Slot1", 0),
            getPropNum("Slot2", 1),
            getPropNum("Slot3", 2),
            getPropNum("Slot4", 3),
            getPropNum("Slot5", 4),
            getPropNum("Slot6", 5)
        ] as Array<Number>;
    }

    private function getPropNum(key as String, fallback as Number) as Number {
        try {
            var v = Application.Properties.getValue(key);
            if (v instanceof Number) { return v; }
        } catch (e) {}
        return fallback;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _w = dc.getWidth();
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

    private function smallFit(dc as Graphics.Dc, str as String, vx as Number, vy as Number, align as Number, maxWVirtual as Number) as Void {
        var chars = str.toCharArray();
        var maxW = X(maxWVirtual);
        var cell = SC;
        var gap = SG;
        var adv = SADV;
        var boxH = 14;

        if (_w >= 390) {
            cell = 3; gap = 1; adv = 23; boxH = 20;
            if (textWidth(chars, cell, gap, adv) > maxW) {
                cell = 3; gap = 0; adv = 18;
                if (textWidth(chars, cell, gap, adv) > maxW) {
                    cell = 2; gap = 1; adv = 17;
                    if (textWidth(chars, cell, gap, adv) > maxW) {
                        cell = 2; gap = 0; adv = 12;
                    }
                }
            }
        } else {
            adv = (_w >= 280) ? 17 : ((_w <= 240) ? 14 : SADV);
            if (textWidth(chars, cell, gap, adv) > maxW) {
                cell = 2; gap = 0; adv = 12;
                if (textWidth(chars, cell, gap, adv) > maxW) {
                    cell = 2; gap = 0; adv = 11;
                    if (textWidth(chars, cell, gap, adv) > maxW) {
                        cell = 1; gap = 1; adv = 10;
                        if (textWidth(chars, cell, gap, adv) > maxW) {
                            cell = 1; gap = 0; adv = 6;
                        }
                    }
                }
            }
        }
        var h = 5 * (cell + gap) - gap;
        var dy = (boxH - h) / 2;
        drawDots(dc, str, X(vx), X(vy) + dy, align, cell, gap, adv);
    }

    // ---------- micro 3x5 pixel text & badges ----------
    private function microWidth(chars as Array<Char>, scale as Number) as Number {
        var n = 0;
        for (var i = 0; i < chars.size(); i++) {
            var g = _micro[chars[i]];
            var w = (g == null) ? 3 : g[0];
            n += w * scale + ((i < chars.size() - 1) ? scale : 0);
        }
        return n;
    }

    private function drawMicro(dc as Graphics.Dc, str as String, x as Number, y as Number, align as Number, scale as Number) as Void {
        var chars = str.toCharArray();
        if (align == 1) { x -= microWidth(chars, scale); }
        else if (align == 2) { x -= microWidth(chars, scale) / 2; }
        for (var i = 0; i < chars.size(); i++) {
            var g = _micro[chars[i]];
            if (g == null) { x += 4 * scale; continue; }
            var w = g[0];
            for (var r = 0; r < 5; r++) {
                var bits = g[r + 1];
                if (bits == 0) { continue; }
                for (var c = 0; c < w; c++) {
                    if (((bits >> (w - 1 - c)) & 1) == 1) {
                        dc.fillRectangle(x + c * scale, y + r * scale, scale, scale);
                    }
                }
            }
            x += (w + 1) * scale;
        }
    }

    private function drawBadge(dc as Graphics.Dc, label as String, cx as Number, cy as Number, filled as Boolean) as Void {
        var sc = (_w >= 390) ? 2 : 1;
        var chars = label.toCharArray();
        var tw = microWidth(chars, sc);
        var bw = tw + 6 * sc;
        var minBw = 20 * sc;
        if (bw < minBw) { bw = minBw; }
        var bh = (sc == 2) ? 18 : 11;
        var bx = cx - bw / 2;
        var by = cy - bh / 2;
        var ty = cy - (5 * sc) / 2;
        if (filled) {
            dc.setColor(_accentColor, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(bx, by, bw, bh, 2 * sc);
            dc.setColor(_bgColor, Graphics.COLOR_TRANSPARENT);
            drawMicro(dc, label, cx, ty, 2, sc);
        } else {
            dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
            dc.drawRoundedRectangle(bx, by, bw, bh, 2 * sc);
            drawMicro(dc, label, cx, ty, 2, sc);
        }
    }

    private function drawScrew(dc as Graphics.Dc, x as Number, y as Number) as Void {
        var px = X(x);
        var py = X(y);
        var r = X(7);
        dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(px, py, r);
        dc.setColor(_bgColor, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth((_w >= 390) ? 3 : 2);
        var d = r / 2;
        dc.drawLine(px - d, py - d, px + d, py + d);
        dc.drawLine(px - d, py + d, px + d, py - d);
        dc.setPenWidth(1);
    }

    private function drawChrome(dc as Graphics.Dc, settings as System.DeviceSettings) as Void {
        var sc = (_w >= 390) ? 2 : 1;
        var lineH = (_w >= 390) ? 3 : 2;

        // 4 corner screws
        drawScrew(dc, 50, 68);
        drawScrew(dc, 270, 68);
        drawScrew(dc, 44, 248);
        drawScrew(dc, 276, 248);

        // Date header labels adapting to selected date format
        dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
        if (_dateFormat == 0) {
            drawMicro(dc, "MONTH  DATE", X(127), X(64), 2, sc);
        } else if (_dateFormat == 3) {
            drawMicro(dc, "YY/MM/DD", X(127), X(64), 2, sc);
        } else {
            drawMicro(dc, "DATE  MONTH", X(127), X(64), 2, sc);
        }
        drawMicro(dc, "WEEK DAY", X(218), X(64), 2, sc);

        // Horizontal divider lines
        dc.setColor(_dimColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(X(18), X(132), X(284), lineH);
        dc.fillRectangle(X(18), X(199), X(284), lineH);

        // Notification icon 'N' (highlights when notifications > 0)
        var hasNotif = settings.notificationCount > 0;
        dc.setColor(hasNotif ? _accentColor : _dimColor, Graphics.COLOR_TRANSPARENT);
        drawMicro(dc, "N", X(31), X(145), 2, 2 * sc);

        // 24H / 12H badge
        drawBadge(dc, settings.is24Hour ? "24H" : "12H", X(31), X(169), true);

        // Seconds up/down triangles on right
        dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
        var tx = X(301);
        var ty1 = X(147);
        var ty2 = X(185);
        var tw = 3 * sc;
        var th = 4 * sc;
        dc.fillPolygon([[tx, ty1], [tx - tw, ty1 + th], [tx + tw, ty1 + th]]);
        dc.fillPolygon([[tx, ty2 + th], [tx - tw, ty2], [tx + tw, ty2]]);
    }

    // ---------- main draw ----------
    function onUpdate(dc as Graphics.Dc) as Void {
        var settings = System.getDeviceSettings();
        var clock = System.getClockTime();
        var hour = clock.hour;
        if (!settings.is24Hour) { hour = hour % 12; if (hour == 0) { hour = 12; } }

        // AMOLED burn-in safe Always-On Display (only on AMOLED watches when asleep)
        if (!_awake && settings has :requiresBurnInProtection && settings.requiresBurnInProtection) {
            dc.setColor(_fgColor, Graphics.COLOR_BLACK);
            dc.clear();
            var shift = (clock.min % 5) - 2;
            var aodColor = (_fgColor == 0x000000) ? Graphics.COLOR_WHITE : _fgColor;
            dc.setColor(aodColor, Graphics.COLOR_TRANSPARENT);
            var bcAod = ((6 * _w) / 320.0 + 0.5).toNumber();
            var bgapAod = (_w >= 390) ? 3 : 2;
            drawDots(dc, hour.format("%02d"), X(56) + shift, X(146) + shift, 0, bcAod, bgapAod, X(108) - X(56));
            drawDots(dc, clock.min.format("%02d"), X(171) + shift, X(146) + shift, 0, bcAod, bgapAod, X(223) - X(171));
            var cxAod = _w / 2 - bcAod / 2 + shift;
            dc.fillRectangle(cxAod, X(154) + shift, bcAod, bcAod);
            dc.fillRectangle(cxAod, X(171) + shift, bcAod, bcAod);
            return;
        }

        dc.setColor(_fgColor, _bgColor);
        dc.clear();

        var act = ActivityMonitor.getInfo();
        var stats = System.getSystemStats();

        drawChrome(dc, settings);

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
        dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
        var bc = ((7 * _w) / 320.0 + 0.5).toNumber();
        var bgap = (_w >= 390) ? 3 : ((_w >= 280) ? 2 : 1);
        drawDots(dc, hour.format("%02d"), X(56), X(146), 0, bc, bgap, X(108) - X(56));
        drawDots(dc, clock.min.format("%02d"), X(171), X(146), 0, bc, bgap, X(223) - X(171));
        var cx = _w / 2 - bc / 2;
        dc.setColor(_accentColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(cx, X(154) + 1, bc, bc);
        dc.fillRectangle(cx, X(171) + 1, bc, bc);
        dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
        if (_awake) {
            smallFit(dc, clock.sec.format("%02d"), 273, 160, 0, 38);
        }

        // --- date ---
        var info = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var month = info.month as Number;
        var day = info.day as Number;
        var year = (info.year as Number) % 100;
        var dow = info.day_of_week as Number;               // 1 = Sunday
        var dateStr = "";
        if (_dateFormat == 0) {
            dateStr = month.format("%02d") + "/" + day.format("%02d");
        } else if (_dateFormat == 1) {
            dateStr = day.format("%02d") + "/" + month.format("%02d");
        } else if (_dateFormat == 2) {
            dateStr = day.format("%02d") + "." + month.format("%02d");
        } else {
            dateStr = year.format("%02d") + "/" + month.format("%02d") + "/" + day.format("%02d");
        }
        smallFit(dc, dateStr, 127, 83, 2, 108);
        smallFit(dc, DOW[dow - 1] as String, 190, 83, 0, 62);

        // week blocks: Monday = 1 block ... Sunday = 7 (strictly inside x=106..214)
        var wd = (dow == 1) ? 7 : dow - 1;
        var bw = X(12);
        var wh = (_w >= 390) ? 9 : 6;
        for (var i = 0; i < 7; i++) {
            dc.setColor(i < wd ? _accentColor : _dimColor, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(X(106 + i * 16), X(114), bw, wh);
        }

        // --- 6 configurable data slots: [bx, by, vx, vy, align, maxWVirtual] ---
        drawSlot(dc, _slots[0], act, stats, settings, [52, 91, 98, 108, 1, 80]);
        drawSlot(dc, _slots[1], act, stats, settings, [268, 91, 222, 108, 0, 80]);
        drawSlot(dc, _slots[2], act, stats, settings, [46, 219, 64, 213, 0, 90]);
        drawSlot(dc, _slots[3], act, stats, settings, [174, 219, 192, 213, 0, 96]);
        drawSlot(dc, _slots[4], act, stats, settings, [74, 249, 92, 243, 0, 66]);
        drawSlot(dc, _slots[5], act, stats, settings, [174, 249, 192, 243, 0, 66]);
    }

    private function drawSlot(dc as Graphics.Dc, fieldId as Number, act as ActivityMonitor.Info,
                              stats as System.Stats, settings as System.DeviceSettings,
                              cfg as Array<Number>) as Void {
        if (fieldId == 20) { return; } // Off
        var pair = getFieldData(fieldId, act, stats, settings);
        var label = pair[0] as String;
        var val = pair[1] as String;
        if (label.length() > 0) {
            drawBadge(dc, label, X(cfg[0]), X(cfg[1]), true);
        }
        dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
        smallFit(dc, val, cfg[2], cfg[3], cfg[4], cfg[5]);
    }

    private function drawStripes(dc as Graphics.Dc, rows as Array<Array<Number> >, lit as Number) as Void {
        var sh = (_w >= 390) ? 3 : 2;
        for (var i = 0; i < rows.size(); i++) {
            var r = rows[i] as Array<Number>;
            dc.setColor(i < lit ? _accentColor : _dimColor, Graphics.COLOR_TRANSPARENT);
            var x0 = X(r[1]);
            dc.fillRectangle(x0, X(r[0]), X(r[2]) - x0 + 1, sh);
        }
    }

    // ---------- 20 Garmin data field providers ----------
    // Returns [badgeLabel, valueString]
    private function getFieldData(id as Number, act as ActivityMonitor.Info,
                                  stats as System.Stats, settings as System.DeviceSettings) as Array<String> {
        if (id == 0) {
            return ["WT", getTemperature(settings)];
        } else if (id == 1) {
            return ["HR", getHeartRate()];
        } else if (id == 2) {
            var metric = settings.distanceUnits == System.UNIT_METRIC;
            var dist = (act.distance != null) ? act.distance as Number : 0;
            var d = metric ? dist / 100000.0 : dist / 160934.4;
            return ["DIS", d.format("%.1f")];
        } else if (id == 3) {
            var steps = (act.steps != null) ? act.steps as Number : 0;
            return ["STP", steps.toString()];
        } else if (id == 4) {
            var bat = (stats.battery + 0.5).toNumber();
            return ["PW", bat.toString()];
        } else if (id == 5) {
            var cal = (act.calories != null) ? act.calories as Number : 0;
            return ["CKL", cal.toString()];
        } else if (id == 6) {
            return ["BAR", getPressure()];
        } else if (id == 7) {
            return ["ALT", getAltitude(settings)];
        } else if (id == 8) {
            return getNextSunEvent(settings);
        } else if (id == 9) {
            return ["O2", getSpO2()];
        } else if (id == 10) {
            return ["VO2", getVO2Max()];
        } else if (id == 11) {
            return ["BB", getBodyBattery()];
        } else if (id == 12) {
            return ["STR", getStress()];
        } else if (id == 13) {
            return ["SOL", getSolarIntensity(stats)];
        } else if (id == 14) {
            if (act has :floorsClimbed && act.floorsClimbed != null) {
                return ["FLR", (act.floorsClimbed as Number).toString()];
            }
            return ["FLR", "--"];
        } else if (id == 15) {
            if (act has :activeMinutesWeek && act.activeMinutesWeek != null) {
                var am = act.activeMinutesWeek;
                if (am != null) { return ["ACT", am.total.toString()]; }
            }
            return ["ACT", "--"];
        } else if (id == 16) {
            if (act has :respirationRate && act.respirationRate != null) {
                return ["RSP", (act.respirationRate as Number).toString()];
            }
            return ["RSP", "--"];
        } else if (id == 17) {
            return ["NTF", settings.notificationCount.toString()];
        } else if (id == 18) {
            if (stats has :batteryInDays && stats.batteryInDays != null) {
                return ["DAY", (stats.batteryInDays as Float).format("%.0f")];
            }
            return ["DAY", "--"];
        } else if (id == 19) {
            return ["RHR", getRestingHR()];
        }
        return ["", ""];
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
            var cc = Weather.getCurrentConditions();
            if (cc != null && cc.temperature != null) {
                var t = cc.temperature as Numeric;
                if (settings.temperatureUnits == System.UNIT_STATUTE) { t = t * 9 / 5.0 + 32; }
                return t.toNumber().toString() + "*";
            }
        }
        return "--*";
    }

    private function getPressure() as String {
        var pa = null as Numeric?;
        if (Toybox has :SensorHistory && SensorHistory has :getPressureHistory) {
            var it = SensorHistory.getPressureHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var s = it.next();
            if (s != null && s.data != null) { pa = s.data as Numeric; }
        }
        if (pa == null) {
            var ai = Activity.getActivityInfo();
            if (ai != null && ai has :ambientPressure && ai.ambientPressure != null) {
                pa = ai.ambientPressure as Numeric;
            }
        }
        if (pa == null) { return "---"; }
        if (_pressureUnit == 1) {
            return (pa * 0.00750062 + 0.5).toNumber().toString();
        }
        return (pa / 100.0 + 0.5).toNumber().toString();
    }

    private function getAltitude(settings as System.DeviceSettings) as String {
        var alt = null as Numeric?;
        var ai = Activity.getActivityInfo();
        if (ai != null && ai.altitude != null) {
            alt = ai.altitude as Numeric;
        }
        if (alt == null && Toybox has :SensorHistory && SensorHistory has :getElevationHistory) {
            var it = SensorHistory.getElevationHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var s = it.next();
            if (s != null && s.data != null) { alt = s.data as Numeric; }
        }
        if (alt == null) { return "---"; }
        if (settings.elevationUnits == System.UNIT_STATUTE) {
            alt = alt * 3.28084;
        }
        return alt.toNumber().toString();
    }

    private function formatMoment(m as Time.Moment, is24Hour as Boolean) as String {
        var info = Gregorian.info(m, Time.FORMAT_SHORT);
        var h = info.hour as Number;
        if (!is24Hour) {
            h = h % 12;
            if (h == 0) { h = 12; }
        }
        return h.format("%02d") + ":" + (info.min as Number).format("%02d");
    }

    private function getNextSunEvent(settings as System.DeviceSettings) as Array<String> {
        var loc = null as Position.Location?;
        if (Toybox has :Weather) {
            var cc = Weather.getCurrentConditions();
            if (cc != null && cc.observationLocationPosition != null) {
                loc = cc.observationLocationPosition;
            }
        }
        if (loc == null) {
            var ai = Activity.getActivityInfo();
            if (ai != null && ai.currentLocation != null) {
                loc = ai.currentLocation;
            }
        }
        if (loc != null && Toybox has :Weather && Weather has :getSunrise && Weather has :getSunset) {
            var now = Time.now();
            var sr = Weather.getSunrise(loc, now);
            var ss = Weather.getSunset(loc, now);
            if (sr != null && sr.greaterThan(now)) {
                return ["SR", formatMoment(sr, settings.is24Hour)];
            }
            if (ss != null && ss.greaterThan(now)) {
                return ["SS", formatMoment(ss, settings.is24Hour)];
            }
            var tomorrow = now.add(new Time.Duration(86400));
            var nextSr = Weather.getSunrise(loc, tomorrow);
            if (nextSr != null) {
                return ["SR", formatMoment(nextSr, settings.is24Hour)];
            }
        }
        return ["SUN", "--:--"];
    }

    private function getSpO2() as String {
        if (Toybox has :SensorHistory && SensorHistory has :getOxygenSaturationHistory) {
            var it = SensorHistory.getOxygenSaturationHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var s = it.next();
            if (s != null && s.data != null) {
                return (s.data as Numeric).toNumber().toString() + "%";
            }
        }
        return "--%";
    }

    private function getVO2Max() as String {
        var prof = UserProfile.getProfile();
        if (prof != null) {
            if (prof has :vo2maxRunning && prof.vo2maxRunning != null) {
                return (prof.vo2maxRunning as Number).toString();
            }
            if (prof has :vo2maxCycling && prof.vo2maxCycling != null) {
                return (prof.vo2maxCycling as Number).toString();
            }
        }
        return "--";
    }

    private function getBodyBattery() as String {
        if (Toybox has :SensorHistory && SensorHistory has :getBodyBatteryHistory) {
            var it = SensorHistory.getBodyBatteryHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var s = it.next();
            if (s != null && s.data != null) {
                return (s.data as Numeric).toNumber().toString();
            }
        }
        return "--";
    }

    private function getStress() as String {
        if (Toybox has :SensorHistory && SensorHistory has :getStressHistory) {
            var it = SensorHistory.getStressHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var s = it.next();
            if (s != null && s.data != null) {
                return (s.data as Numeric).toNumber().toString();
            }
        }
        return "--";
    }

    private function getSolarIntensity(stats as System.Stats) as String {
        if (stats has :solarIntensity && stats.solarIntensity != null) {
            var sol = (stats.solarIntensity as Numeric).toNumber();
            if (sol < 0) { sol = 0; }
            return sol.toString() + "%";
        }
        return "--%";
    }

    private function getRestingHR() as String {
        var prof = UserProfile.getProfile();
        if (prof != null && prof has :restingHeartRate && prof.restingHeartRate != null) {
            return (prof.restingHeartRate as Number).toString();
        }
        return "--";
    }

    function onExitSleep() as Void { _awake = true;  WatchUi.requestUpdate(); }
    function onEnterSleep() as Void { _awake = false; WatchUi.requestUpdate(); }
}
