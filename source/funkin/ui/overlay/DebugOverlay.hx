package funkin.ui.overlay;

import funkin.graphics.InputObject;
import funkin.util.HeapsUtil;
import funkin.util.MemoryUtil;
import h2d.Object;
import h2d.Graphics;
import h2d.Text;
import h2d.Bitmap;
import h2d.RenderContext;
import h3d.mat.Texture;

class DebugOverlay extends InputObject
{
  public static final DISPLAY_WIDTH:Int = 234;
  public static final DISPLAY_RIM:Float = 4;
  public static final DISPLAY_PADDING:Float = 8;
  public static final DISPLAY_ROUNDING:Float = 10;

  public var show(default, set):Bool = true;

  function set_show(value:Bool):Bool
  {
    if (value)
    {
      debugTxt = new Text(hxd.res.DefaultFont.get());
      debugTxt.scale(1.25);

      displayBG = new Bitmap(null, this);
      refreshGraphic();
      addChild(debugTxt);
      displayBG.x = 10;
      displayBG.y = 10;
      debugTxt.x = displayBG.x + DISPLAY_RIM + DISPLAY_PADDING;
      debugTxt.y = displayBG.y + DISPLAY_RIM + DISPLAY_PADDING;
    }
    else
    {
      if (children.contains(displayBG)) removeChild(displayBG);
      if (children.contains(debugTxt)) removeChild(debugTxt);
    }

    show = value;

    return value;
  }

  public var showCache:Bool = true;

  public var hovered:Bool = false;
  public var beingHeld:Bool = false;
  public var locked:Bool = false;

  public var prevX:Float = 0;
  public var prevY:Float = 0;

  public var prevMouseX:Float = 0;
  public var prevMouseY:Float = 0;

  public var mouseDeltaX:Float = 0;
  public var mouseDeltaY:Float = 0;

  private var displayBG:Bitmap;
  private var debugTxt:Text;

  public var peakMem:Float;

  var lineCount:Int = 0;
  var prevLineCount:Int = 0;

  override function sync(ctx:RenderContext):Void
  {
    if (debugTxt != null && displayBG != null && children.contains(displayBG) && children.contains(debugTxt))
    {
      var win = HeapsUtil.getAppWithScene(getScene()).win;
      hovered = win.mouseX > displayBG.x
        && win.mouseX < displayBG.x + displayBG.tile.width
        && win.mouseY > displayBG.y
        && win.mouseY < displayBG.y + displayBG.tile.height;

      if (beingHeld)
      {
        mouseDeltaX = win.mouseX - prevMouseX;
        mouseDeltaY = win.mouseY - prevMouseY;

        displayBG.x = prevX + mouseDeltaX;
        displayBG.y = prevY + mouseDeltaY;

        debugTxt.x = displayBG.x + DISPLAY_RIM + DISPLAY_PADDING;
        debugTxt.y = displayBG.y + DISPLAY_RIM + DISPLAY_PADDING;
      }

      debugTxt.text = 'FPS: ' + Std.string(Math.floor(h3d.Engine.getCurrent().fps));
      var mem = MemoryUtil.getMemory();
      var noFormat = MemoryUtil.getMemory(null, false);
      if (noFormat.num > peakMem) peakMem = noFormat.num;
      var peak = MemoryUtil.getMemory(peakMem);
      var unit = MemoryUtil.getUnitShort(mem.unit);
      var peakUnit = MemoryUtil.getUnitShort(peak.unit);
      debugTxt.text += '\nMEM: ' + Std.string(mem.num) + ' $unit / ' + Std.string(peak.num) + ' $peakUnit';
      if (showCache)
      {
        debugTxt.text += '\n - CACHE -';
        debugTxt.text += '\nANIMS: ${Cache.animations.all.length}';
        debugTxt.text += '\nTILES: ${Cache.tiles.all.length}';
        debugTxt.text += '\nMA_SOUNDS: ${Cache.ma_sounds.length}';
        debugTxt.text += '\nSOUNDS: ${Cache.sounds.all.length}';
        debugTxt.text += '\nTEX: ${Cache.textures.all.length}';
      }
      lineCount = Math.ceil((debugTxt.textHeight + debugTxt.lineSpacing) / (debugTxt.font.lineHeight + debugTxt.lineSpacing));
      if (needsRefresh()) refreshGraphic();
      prevLineCount = lineCount;
    }

    super.sync(ctx);
  }

  override function mousePush(event:ControlEvent):Void
  {
    if (locked) return;
    if (hovered)
    {
      var win = HeapsUtil.getAppWithScene(getScene()).win;
      prevX = displayBG.x;
      prevY = displayBG.y;
      prevMouseX = win.mouseX;
      prevMouseY = win.mouseY;
      beingHeld = true;
    }
  }

  override function mouseRelease(event:ControlEvent):Void
  {
    if (beingHeld)
    {
      var win = HeapsUtil.getAppWithScene(getScene()).win;

      mouseDeltaX = win.mouseX - prevMouseX;
      mouseDeltaY = win.mouseY - prevMouseY;

      displayBG.x = prevX + mouseDeltaX;
      displayBG.y = prevY + mouseDeltaY;

      debugTxt.x = displayBG.x + DISPLAY_RIM + DISPLAY_PADDING;
      debugTxt.y = displayBG.y + DISPLAY_RIM + DISPLAY_PADDING;

      beingHeld = false;
    }
  }

  override function keyPush(event:ControlEvent):Void
  {
    if (KeyCodes.fromInt(event.keyCode) == 'F7') locked = !locked;
  }

  function needsRefresh():Bool
  {
    return prevLineCount != lineCount;
  }

  function refreshGraphic():Void
  {
    var h = Std.int((debugTxt.textHeight + debugTxt.lineSpacing) * debugTxt.scaleY + DISPLAY_RIM * 2 + DISPLAY_PADDING * 2);
    var g = new Graphics();
    g.beginFill(0x353535, 0.5);
    g.drawRoundedRect(0, 0, DISPLAY_WIDTH, h, DISPLAY_ROUNDING);
    g.endFill();

    g.beginFill(0x555555, 0.5);
    g.drawRoundedRect(DISPLAY_RIM, DISPLAY_RIM, DISPLAY_WIDTH - DISPLAY_RIM * 2, h - DISPLAY_RIM * 2, DISPLAY_ROUNDING);
    g.endFill();

    var t = new Texture(DISPLAY_WIDTH, h, [Target]);
    g.drawTo(t);
    g = null;

    displayBG.tile = h2d.Tile.fromTexture(t);
  }
}
