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
  public var show(default, set):Bool = true;

  function set_show(value:Bool):Bool
  {
    if (value)
    {
      var g = new Graphics();
      g.beginFill(0x353535, 0.5);
      g.drawRoundedRect(0, 0, 200, 42, 5);
      g.endFill();

      var r = 4;
      g.beginFill(0x555555, 0.5);
      g.drawRoundedRect(r, r, 200 - r * 2, 42 - r * 2, 5);
      g.endFill();

      var t = new Texture(200, 42, [Target]);
      g.drawTo(t);
      g = null;

      displayBG = new Bitmap(h2d.Tile.fromTexture(t), this);
      fpsTxt = new Text(hxd.res.DefaultFont.get(), this);
      memTxt = new Text(hxd.res.DefaultFont.get(), this);
      displayBG.x += 10;
      displayBG.y += 10;
      fpsTxt.x += displayBG.x + r * 2;
      fpsTxt.y += 15;
      memTxt.x += displayBG.x + r * 2;
      memTxt.y += 30;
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
