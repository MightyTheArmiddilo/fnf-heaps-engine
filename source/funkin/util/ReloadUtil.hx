package funkin.util;

@:access(Main)
class ReloadUtil
{
  public static function reloadAssets():Void
  {
    trace('Reloading...');

    var assetsPath = #if REDIRECT_ASSETS '../../../../' + #end
    'assets';

    var allAssets = AssetUtil.getFilesInDir('', a -> return !a.entry.isDirectory);

    for (asset in allAssets)
    {
      if (asset.entry.extension == 'png') asset.toTexture().dispose();
      if (asset.entry.extension == 'ogg') asset.toSound().dispose();
      asset.watch(() -> {});
    }

    #if FEATURE_YURI funkin.graphics.Yuri.cleanup(); #end
    h3d.Engine.getCurrent().clear();
    @:privateAccess h3d.Engine.getCurrent().textureColorCache.clear();
    @:privateAccess h3d.Engine.getCurrent().resCache.clear();
    funkin.Cache.cleanup(true, true);
    funkin.data.NoteStyleHandler.cleanup();
    hxd.Res.loader.dispose();
    for (app in Global.contexts)
    {
      app.app.s2d.removeChildren();
      app.app.s3d.removeChildren();
    }
    hl.Gc.major();
    Main.setupFileSystem(assetsPath);
    Main.initializeClasses();
    Main.initializeCache();

    for (app in Global.contexts)
    {
      if (app.app is App)
      {
        var savedConstructors = [];
        var cApp:App = cast app.app;

        while (cApp.topScenes.length > 0)
        {
          var scene = cApp.topScenes[0];
          var cls = Type.getClass(scene);
          var constructor = function() {
            return Type.createInstance(cls, []);
          };

          if (scene is funkin.ui.Scene
            && cast(scene, funkin.ui.Scene).constructor != null) constructor = cast(scene, funkin.ui.Scene).constructor;

          savedConstructors.push(constructor);

          cApp.removeScene2D(scene);
        }

        for (constructor in savedConstructors)
        {
          cApp.addScene2D(constructor());
        }
      }

      var s2d = app.app.s2d;
      var cls = Type.getClass(s2d);
      var constructor = function() {
        return Type.createInstance(cls, []);
      };
      if (s2d is funkin.ui.Scene && cast(s2d, funkin.ui.Scene).constructor != null) constructor = cast(s2d, funkin.ui.Scene).constructor;
      app.app.setScene(constructor());
    }
  }
}
