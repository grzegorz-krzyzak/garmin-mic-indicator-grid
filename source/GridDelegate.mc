// SPDX-License-Identifier: Apache-2.0
import Toybox.Lang;
import Toybox.WatchUi;

//! UP / DOWN or a swipe: the other screen. BACK: the system closes the app (and the microphone with it).
class GridDelegate extends WatchUi.BehaviorDelegate {

    private var _view as GridView;

    function initialize(view as GridView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.otherScreen();
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.otherScreen();
        return true;
    }

    function onSwipe(event as WatchUi.SwipeEvent) as Boolean {
        var direction = event.getDirection();
        if (direction == WatchUi.SWIPE_LEFT || direction == WatchUi.SWIPE_RIGHT) {
            _view.otherScreen();
            return true;
        }
        return false;
    }
}
