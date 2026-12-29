package funkin;

/**
 * This Scene is a daughter to Main and sets up stuff that Main can't set up.
 */
@:access(Main)
class InitScene extends funkin.ui.Scene
{
  override public function create():Void
  {
    funkin.input.Controls.init();
    funkin.input.Input.init();

    cast(funkin.util.HeapsUtil.getAppWithScene(this).app, App).updateSignal.add(Main.loopFunc);
    hxd.System.setLoop(Main.mainLoop);

    cast(funkin.util.HeapsUtil.getAppWithScene(this).app, App).addScene2D(new funkin.ui.overlay.OverlayScene());
    // funkin.util.HeapsUtil.getAppWithScene(this).win.displayMode = Borderless;

    Main.initializeCache();

    var params =
      {
        song: 'blissful',
        variation: 'erect',
        difficulty: 'nightmare'
      };
    Global.contexts[0].app.setScene(new funkin.ui.loading.LoadingScene(funkin.game.FunkinScene.queryAssets.bind(params),
      () -> new funkin.game.FunkinScene(params)));
  }
}
