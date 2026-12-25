package funkin.graphics;

#if FEATURE_YURI
import h2d.RenderContext;
import funkin.util.YuriUtil;
import h2d.Object;
#if target.threaded import sys.thread.Thread; #end

/**
 * YUUUUURRRRIIIIIIIIIIIIIIIIIIIIII
 */
class Yuri extends Sprite
{
  public static var yuri:Map<String, Tile> = [];

  public static function cleanup()
  {
    yuri.clear();
  }

  #if target.threaded public var waitingForThread:Bool = false; #end
  #if target.threaded public var wasWaiting:Bool = false; #end

  var res:Null<Array<hxd.res.Any>>;
  var url:Null<Array<String>>;

  var targetSize:Null<Float>;

  public function new(?parent:Object, ?size:Null<Float>)
  {
    super(parent, false);

    animated = false;

    targetSize = size;

    newImage();
  }

  public function newImage():Void
  {
    #if target.threaded
    Thread.create(() -> {
      var url = YuriUtil.getRandomImage();
      if (yuri.exists(url))
      {
        tile = yuri[url];
        var bigger = tile.height > tile.width ? tile.height : tile.width;
        scaleX = targetSize / bigger;
        scaleY = targetSize / bigger;
        waitingForThread = false;
        wasWaiting = true;
      }
      else
      {
        this.url ??= [];
        this.url.push(url);
        res ??= [];
        res.push(YuriUtil.getTileByImage(url));
      }
    });

    waitingForThread = true;
    #else
    var url = YuriUtil.getRandomImage();
    if (yuri.exists(url))
    {
      tile = yuri[url];
      var bigger = tile.height > tile.width ? tile.height : tile.width;
      scaleX = targetSize / bigger;
      scaleY = targetSize / bigger;
      waitingForThread = false;
      wasWaiting = true;
    }
    else
    {
      this.url ??= [];
      this.url.push(url);
      res ??= [];
      res.push(YuriUtil.getTileByImage(url));
    }
    #end
  }

  override function sync(ctx:RenderContext)
  {
    #if target.threaded
    if (waitingForThread)
    {
      if (res != null && url != null && res.length > 0 && url.length > 0)
      {
        for (i in 0...res.length)
        {
          var r = res[i];
          var u = url[i];
          tile = Tile.fromh2d(r.toTile());
          yuri[u] = tile;
          var bigger = tile.height > tile.width ? tile.height : tile.width;
          scaleX = targetSize / bigger;
          scaleY = targetSize / bigger;
        }
        res = null;
        url = null;
        waitingForThread = false;
        wasWaiting = true;
      }
    }
    else if (wasWaiting) wasWaiting = false;
    #else
    if (res != null && url != null && res.length > 0 && url.length > 0)
    {
      for (i in 0...res.length)
      {
        var r = res[i];
        var u = url[i];
        tile = Tile.fromh2d(r.toTile());
        yuri[u] = tile;
        var bigger = tile.height > tile.width ? tile.height : tile.width;
        scaleX = targetSize / bigger;
        scaleY = targetSize / bigger;
      }
      res = null;
      url = null;
      waitingForThread = false;
      wasWaiting = true;
    }
    #end
  }
}
#end
