package funkin.ui.loading;

import funkin.audio.Sound;
import funkin.util.HeapsUtil;
import hxd.Res;
import h2d.Graphics;

class LoadingScene extends Scene
{
  public static final BAR_WIDTH = 500;

  public var progress:Float = 0;
  public var progressBar:Graphics;
  public var progressBarBG:Graphics;
  public var progressBarTracker:Graphics;
  public var assetQuery:Void->Array<AssetPath>;
  public var assetsToLoad:Array<AssetPath> = [];
  public var tasks:Array<Void->Void> = [];
  public var totalTasks:Int;
  public var destination:Void->h2d.Scene;
  public var finished:Bool = false;
  public var moving:Bool = false;

  public function new(?assetQuery:Void->Array<AssetPath>, dest:Void->h2d.Scene)
  {
    super();

    constructor = () -> {
      return new LoadingScene(assetQuery, dest);
    }

    this.assetQuery = assetQuery ?? () -> [];

    destination = dest;
  }

  override public function create():Void
  {
    super.create();

    trace(' LOADING '.bg_white().bold() + ' Entered LoadingScene');

    assetsToLoad = assetQuery();

    // let's have the cleanups run in a task
    tasks.push(() -> {
      Cache.cleanup();
      funkin.data.NoteStyleHandler.cleanup();
    });

    for (asset in assetsToLoad)
    {
      tasks.push(() -> {
        if (!Res.loader.exists(asset.path)) return;
        switch (asset.type)
        {
          case IMAGE:
            Cache.textures.add(Res.load(asset.path).toTexture(), asset.path);
          case SOUND:
            Cache.sounds.add(new Sound(asset.path), asset.path);
          case TEXT:
            Res.load(asset.path).entry.getText();
          case UNKNOWN:
        }
        if (asset.type != UNKNOWN) trace(' LOADING '.bg_white().bold() + ' Loaded ${asset.type} asset with path ${asset.path}');
      });
    }

    tasks.reverse();

    totalTasks = tasks.length;

    progressBarBG = new Graphics(this);
    progressBarBG.x = width / 2 - BAR_WIDTH / 2 - 4;
    progressBarBG.y = height - 104;

    if (Cache.tiles.exists('loading:barBG')) progressBarBG.tile = Cache.tiles.get('loading:barBG');
    else
    {
      progressBarBG.clear();
      progressBarBG.beginFill(0x555555);
      progressBarBG.drawRect(0, 0, BAR_WIDTH + 8, 28);
      progressBarBG.endFill();
      Cache.tiles.add(progressBarBG.tile, 'loading:barBG', true);
    }

    progressBarTracker = new Graphics(this);
    progressBarTracker.x = width / 2 - BAR_WIDTH / 2;
    progressBarTracker.y = height - 103;

    if (Cache.tiles.exists('loading:barTrack')) progressBarTracker.tile = Cache.tiles.get('loading:barTrack');
    else
    {
      progressBarTracker.clear();
      progressBarTracker.beginFill(0x00FF00);
      progressBarTracker.drawRect(0, 0, 3, 26);
      progressBarTracker.endFill();
      Cache.tiles.add(progressBarTracker.tile, 'loading:barTrack', true);
    }

    progressBar = new Graphics(this);
    progressBar.x = width / 2 - BAR_WIDTH / 2;
    progressBar.y = height - 100;

    if (Cache.tiles.exists('loading:bar')) progressBar.tile = Cache.tiles.get('loading:bar');
    else
    {
      progressBar.clear();
      progressBar.beginFill(0xFFFFFF);
      progressBar.drawRect(0, 0, BAR_WIDTH, 20);
      progressBar.endFill();
      Cache.tiles.add(progressBar.tile, 'loading:bar', true);
    }

    progressBar.scaleX = 0;

    trace(' LOADING '.bg_white().bold() + ' Running $totalTasks loading tasks...');
  }

  override function sync(ctx:h2d.RenderContext):Void
  {
    super.sync(ctx);

    if (moving) return;

    if (finished)
    {
      moving = true;
      HeapsUtil.getAppWithScene(this).app.setScene(destination());
    }

    // we have here a sort of time budget here that lets multiple smaller tasks
    // run together in a frame, to keep the loading speed steady
    var start = haxe.Timer.stamp();
    while (haxe.Timer.stamp() - start < 1 / 60)
    {
      if (tasks.length > 0)
      {
        var task = tasks.pop();
        task();

        var p = (totalTasks - tasks.length) / totalTasks;
        progress = Math.isNaN(p) ? 1 : p;
      }
      else
      {
        finished = true;
        break;
      }
    }

    progressBar.scaleX = progress;
    progressBarTracker.x = width / 2 - BAR_WIDTH / 2 + BAR_WIDTH * progress;

    // we'll check if finished is true on the next frame so the graphic shows 100%
    // before moving on
  }
}

@:structInit
class AssetPath
{
  public var path:String;

  public var type:AssetType;
}

enum abstract AssetType(String)
{
  var IMAGE;
  var SOUND;
  var TEXT;
  var UNKNOWN;
}
