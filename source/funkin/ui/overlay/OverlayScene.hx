package funkin.ui.overlay;

import h2d.RenderContext;
import funkin.input.InputQueue;
import hxd.Key;
#if FEATURE_YURI
import funkin.graphics.Yuri;
#end

class OverlayScene extends Scene
{
  public var showDebug(get, set):Bool;

  function get_showDebug():Bool
  {
    return debug.show;
  }

  function set_showDebug(value:Bool):Bool
  {
    return debug.show = value;
  }

  public var debug:DebugOverlay;

  #if FEATURE_YURI
  public var yuri:Yuri;
  public var yuriActive:Bool = true;

  public var timed:Bool = false;
  public var timer:Float = YURI_TIMER_MAX;

  public static final YURI_TIMER_MAX:Float = 1;
  #end

  public function new(showDebug:Bool = true)
  {
    super();

    debug = new DebugOverlay(this);

    this.showDebug = showDebug;

    #if FEATURE_YURI
    yuri = new Yuri(this, 400);
    yuri.alpha = 0.8;
    #end
  }

  override function sync(ctx:RenderContext)
  {
    #if FEATURE_YURI
    if (yuriActive #if target.threaded && yuri.wasWaiting #end) yuri.x = width - yuri.tile.width * yuri.scaleX;
    #end

    super.sync(ctx);

    #if FEATURE_YURI
    yuri.visible = yuri.active = yuriActive;

    if (!yuriActive) yuri.tile = null;

    if (Key.isPressed(Key.Y))
    {
      if (Key.isDown(Key.ALT)) if (Key.isDown(Key.CTRL)) if (Key.isDown(Key.SHIFT)) yuriActive = !yuriActive;
      else
      {
        for (i in Yuri.yuri)
        {
          i.dispose();
          i = null;
        }
        Yuri.yuri.clear();
      }
      else
        timed = !timed;
      else if (yuriActive) yuri.newImage();
    }

    if (yuriActive && timed #if target.threaded && !yuri.waitingForThread #end)
    {
      timer -= dt;
      while (timer <= 0)
      {
        timer += YURI_TIMER_MAX;
        yuri.newImage();
      }
    }
    #end
  }
}
