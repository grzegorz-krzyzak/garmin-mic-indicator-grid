// SPDX-License-Identifier: Apache-2.0
import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Opens the microphone so the watch shows its own microphone sign, and draws a grid to read where the
//! sign sits. The audio is dropped as it comes; the app has no permission to send anything.
class GridApp extends Application.AppBase {

    const VERSION = "0.1.0";

    var mic as Microphone;

    function initialize() {
        AppBase.initialize();
        mic = new Microphone();
    }

    function onStart(state as Dictionary?) as Void {
        mic.start();
    }

    function onStop(state as Dictionary?) as Void {
        mic.stop();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var view = new GridView(mic, VERSION);
        return [view, new GridDelegate(view)];
    }
}
