package funkin.util;

import hxd.impl.AppContext;
import h2d.Scene;
import hxd.App as HeapsApp;

class HeapsUtil
{
  public static function appHasScene(app:HeapsApp, scene:Scene)
  {
    var r = app.s2d == scene;

    if (app is App)
    {
      var castApp:App = cast app;
      r = r || castApp.topScenes.contains(scene);
    }

    return r;
  }

  public static function getAppWithScene(scene:Scene):Null<AppContext>
  {
    for (a in Global.contexts)
    {
      if (HeapsUtil.appHasScene(a.app, scene)) return a;
    }

    return null;
  }
}
