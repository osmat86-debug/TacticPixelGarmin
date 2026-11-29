import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class TacticPixelApp extends Application.AppBase {
    private var _view as TacticPixelView?;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        _view = new TacticPixelView();
        return [_view as TacticPixelView];
    }

    function onSettingsChanged() as Void {
        if (_view != null) {
            _view.loadSettings();
        }
        WatchUi.requestUpdate();
    }
}
