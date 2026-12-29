package;

import funkin.util.AssetUtil;
import funkin.input.Controls.KeyCodes;
import funkin.input.Controls.ControlEvent;
import hxd.res.Loader;
import hxd.fs.LocalFileSystem;
import funkin.Global;

using StringTools;
using funkin.util.AnsiUtil;

/**
 * This class is what the game enters through, it sets a few things up.
 */
class Main
{
  static final startingWidth:Int = 1280;

  static final startingHeight:Int = 720;

  static final title:String = 'Friday Night Funkin\': Kinetic Engine';

  static final startingScene:Class<h2d.Scene> = funkin.InitScene;

  static public final loopSignal:funkin.util.Signal<Void->Void> = new funkin.util.Signal<Void->Void>(function() {
    for (h in loopSignal.handlers)
    {
      if (h == null || h.listener == null) continue;
      h.listener();
      if (h.dispatchOnce) loopSignal.remove(h.listener);
    }
  });

  static function main():Void
  {
    hl.UI.closeConsole();

    trace(' KINETIC ENGINE '.bg_orange().bold() + ' Let\'s get funky!');

    hxd.res.Resource.LIVE_UPDATE = true;

    #if REDIRECT_ASSETS
    setupFileSystem('../../../../assets');
    #else
    setupFileSystem('assets');
    #end

    @:privateAccess hxd.snd.Manager.get().targetRate = 480000;

    var startingApp = Global.newContext(new funkin.App(startingScene));
    startingApp.win.resize(startingWidth, startingHeight);
    @:privateAccess startingApp.win.window.center();
    startingApp.win.title = title;
    startingApp.win.vsync = false;
    startingApp.win.setIcon(funkin.macro.AppIcon.getAppIcon().toBitmap());

    initializeClasses();

    /*for (p in AssetUtil.getFilesInDir('plugins', function(res:hxd.res.Any) {
        return res.entry.extension == 'hl';
      }))
      {
        trace('assets/' + p.entry.path);
        HLApi.loadPlugin('assets/' + p.entry.path);
    }*/
  }

  static function initializeClasses():Void
  {
    trace('Initializing classes...');

    kinetic.ui.KineticUI.initialize();

    funkin.data.NoteStyleHandler.initialize();

    funkin.data.SongHandler.initialize();

    funkin.game.scoring.Scoring.initialize();

    miniaudio.Miniaudio.init();

    // trace(funkin.data.NoteStyleHandler.noteStyles['funkin'].data.assets.noteSplashes.data);
  }

  /**
   * Caches some permanent entries.
   */
  static function initializeCache():Void
  {
    funkin.Cache.textures.add(hxd.res.DefaultFont.get().tile.getTexture(), 'font:heaps-default', true);

    for (i in 0...1111998)
    {
      if (hxd.res.DefaultFont.get().hasChar(i)) funkin.Cache.tiles.add(hxd.res.DefaultFont.get().getChar(i).t, 'font:heaps-default:$i', true);
    }
  }

  /**
   * `resourcesPath` pointing to a non existent path makes compile die cuz embed,
   * so instead we do it like this, allowing for things like `REDIRECT_ASSETS`.
   * 
   * @param assetPath 
   */
  static function setupFileSystem(assetPath:String):Void
  {
    hxd.Res.loader = new Loader(new LocalFileSystem(assetPath, null));
  }

  static function mainLoop():Void
  {
    loopSignal.dispatch();

    miniaudio.Miniaudio.update();
  }

  static function loopFunc(_:Float):Void
  {
    if (hxd.Key.isPressed(KeyCodes.F5))
    {
      funkin.util.ReloadUtil.reloadAssets();
    }

    if (funkin.input.Controls.get('fullscreen').pressed)
    {
      Global.contexts[0].win.displayMode = Global.contexts[0].win.displayMode == Borderless ? Windowed : Borderless;
    }
  }
}
