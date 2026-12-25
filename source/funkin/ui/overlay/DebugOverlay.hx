package funkin.ui.overlay;

import funkin.util.MemoryUtil;
import h2d.Object;
import h2d.Graphics;
import h2d.Text;
import h2d.Bitmap;
import h2d.RenderContext;
import h3d.mat.Texture;

class DebugOverlay extends Object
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
      fpsTxt = new Text(hxd.res.DefaultFont.get());
      memTxt = new Text(hxd.res.DefaultFont.get());
      fpsTxt.scale(1.25);
      memTxt.scale(1.25);
      var h = Std.int(fpsTxt.textHeight * fpsTxt.scaleY + memTxt.textHeight * memTxt.scaleY + DISPLAY_RIM + DISPLAY_PADDING * 2);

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

      displayBG = new Bitmap(h2d.Tile.fromTexture(t), this);
      addChild(fpsTxt);
      addChild(memTxt);
      displayBG.x += 10;
      displayBG.y += 10;
      fpsTxt.x += displayBG.x + DISPLAY_RIM + DISPLAY_PADDING;
      fpsTxt.y += displayBG.y + DISPLAY_RIM + DISPLAY_PADDING;
      memTxt.x += displayBG.x + DISPLAY_RIM + DISPLAY_PADDING;
      memTxt.y += fpsTxt.y + fpsTxt.textHeight;
    }
    else
    {
      if (children.contains(displayBG)) removeChild(displayBG);
      if (children.contains(fpsTxt)) removeChild(fpsTxt);
      if (children.contains(memTxt)) removeChild(memTxt);
    }

    show = value;

    return value;
  }

  private var displayBG:Bitmap;
  private var fpsTxt:Text;
  private var memTxt:Text;

  public var peakMem:Float;

  override function sync(ctx:RenderContext):Void
  {
    if (fpsTxt != null && memTxt != null && displayBG != null && children.contains(displayBG) && children.contains(fpsTxt) && children.contains(memTxt))
    {
      fpsTxt.text = 'FPS: ' + Std.string(Math.floor(h3d.Engine.getCurrent().fps));
      var mem = MemoryUtil.getMemory();
      var noFormat = MemoryUtil.getMemory(null, false);
      if (noFormat.num > peakMem) peakMem = noFormat.num;
      var peak = MemoryUtil.getMemory(peakMem);
      var unit = MemoryUtil.getUnitShort(mem.unit);
      var peakUnit = MemoryUtil.getUnitShort(peak.unit);
      memTxt.text = 'MEM: ' + Std.string(mem.num) + ' $unit / ' + Std.string(peak.num) + ' $peakUnit';
    }

    super.sync(ctx);
  }
}
