// SPDX-License-Identifier: Apache-2.0
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

//! Two screens. The grid: lines every 5 % of the screen (every 10 % stronger, labelled 20, 40, 60, 80 on the axes
//! through the centre - the band at the edge, where system signs sit, has no text), on a round screen circles
//! every 10 % of the radius - nothing else, so nothing covers or looks like the watch's microphone sign. A
//! light grid on black: the sign stood out best on it (the fenix 8 Solar 51 mm, 2026-12-11). The data: the
//! watch and the microphone, for the second photo.
class GridView extends WatchUi.View {


    private var _mic as Microphone;
    private var _version as String;
    private var _dataScreen as Boolean = false;
    private var _timer as Timer.Timer;

    function initialize(mic as Microphone, version as String) {
        View.initialize();
        _mic = mic;
        _version = version;
        _timer = new Timer.Timer();
    }

    function onShow() as Void {
        // Once a second: the data screen follows the microphone and the connections; the grid does not change
        _timer.start(method(:tick), 1000, true);
    }

    function onHide() as Void {
        _timer.stop();
    }

    function tick() as Void {
        if (_dataScreen) {
            WatchUi.requestUpdate();
        }
    }

    function otherScreen() as Void {
        _dataScreen = !_dataScreen;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        if (_dataScreen) {
            drawData(dc);
        } else {
            drawGrid(dc);
        }
    }

    private function drawGrid(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        var major = w > 300 ? 2 : 1;

        if (System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND) {
            dc.setPenWidth(1);
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            for (var k = 1; k < 10; k++) {
                dc.drawCircle(w / 2, h / 2, (w / 2) * k / 10);
            }
        }
        // Lines every 5 %, every 10 % stronger; the centre lines last, on top
        for (var i = 1; i < 20; i++) {
            if (i == 10) {
                continue;
            }
            var strong = i % 2 == 0;
            dc.setPenWidth(strong ? major : 1);
            dc.setColor(strong ? Graphics.COLOR_LT_GRAY : Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            var x = (w * i + 10) / 20;
            var y = (h * i + 10) / 20;
            dc.drawLine(x, 0, x, h);
            dc.drawLine(0, y, w, y);
        }
        dc.setPenWidth(major);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(w / 2, 0, w / 2, h);
        dc.drawLine(0, h / 2, w, h / 2);

        // Labels 20, 40, 60, 80 beside the lines they name: the 10 % band at the edge stays free of text (the "10"
        // touched the sign on the fenix 8 Solar 51 mm) and the grid stays easy to read
        var font = Graphics.FONT_XTINY;
        var gap = major + 2;
        for (var p = 20; p < 100; p += 20) {
            var x = (w * p + 50) / 100;
            var y = (h * p + 50) / 100;
            dc.drawText(x + gap, h / 2 + gap, font, p.toString(), Graphics.TEXT_JUSTIFY_LEFT);
            dc.drawText(w / 2 + gap, y + gap, font, p.toString(), Graphics.TEXT_JUSTIFY_LEFT);
        }
        dc.setPenWidth(1);
    }

    private function drawData(dc as Graphics.Dc) as Void {
        var s = System.getDeviceSettings();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var shapes = {
            System.SCREEN_SHAPE_ROUND => "round",
            System.SCREEN_SHAPE_SEMI_ROUND => "semi-round",
            System.SCREEN_SHAPE_RECTANGLE => "rectangle"
        };
        var shape = shapes.hasKey(s.screenShape) ? shapes[s.screenShape] : "shape " + s.screenShape;
        var firmware = s.firmwareVersion as Array<Number>;
        // The LTE module: its key is there only on watches that have one (no permission needed to read it)
        var connections = s.connectionInfo;
        var lte = connections.hasKey(:lte)
            ? "yes, " + connectionState((connections[:lte] as System.ConnectionInfo).state)
            : "no";

        var lines = [
            WatchUi.loadResource(Rez.Strings.Watch) as String,
            "Screen " + s.screenWidth + "x" + s.screenHeight + " " + shape,
            "Firmware " + firmware[0] + "." + firmware[1].format("%02d"),
            "Microphone: " + (_mic.isOn() ? "on" : "off"),
            "LTE: " + lte,
            "Phone: " + (s.phoneConnected ? "connected" : "not connected"),
            "UP / DOWN: the grid",
            "Mic Indicator Grid " + _version
        ];
        // The smallest font: the lines must fit inside the round edge on every screen
        var font = Graphics.FONT_XTINY;
        var step = dc.getFontHeight(font);
        var y = (dc.getHeight() - step * lines.size()) / 2;
        for (var i = 0; i < lines.size(); i++) {
            dc.drawText(dc.getWidth() / 2, y + step * i, font, lines[i] as String, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    private function connectionState(state as System.ConnectionState) as String {
        if (state == System.CONNECTION_STATE_CONNECTED) {
            return "connected";
        }
        return state == System.CONNECTION_STATE_NOT_CONNECTED ? "not connected" : "not initialized";
    }
}
