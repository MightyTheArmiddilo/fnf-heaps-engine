package funkin.graphics;

@:access(h2d.Tile)
class Tile extends h2d.Tile
{
  public var name:String;

  public var rotation:Float = 0;

  public var skewX:Float = 0;
  public var skewY:Float = 0;

  override public function sub(x:Float, y:Float, w:Float, h:Float, dx:Float = 0, dy:Float = 0):Tile
  {
    var t = new Tile(innerTex, this.x + x, this.y + y, w, h, dx, dy);
    t.name = name;
    t.rotation = rotation;
    t.skewX = skewX;
    t.skewY = skewY;
    return t;
  }

  public static function fromh2d(t:h2d.Tile):Tile
  {
    var newT = new Tile(t.innerTex, t.x, t.y, t.width, t.height, t.dx, t.dy);
    newT.u = t.u;
    newT.v = t.v;
    newT.u2 = t.u2;
    newT.v2 = t.v2;
    newT.xFlip = t.xFlip;
    newT.yFlip = t.yFlip;

    return newT;
  }

  public static function fromColor(color:Int, ?width = 1, ?height = 1, ?alpha = 1.):Tile
  {
    var t = new Tile(h3d.mat.Texture.fromColor(color, alpha), 0, 0, 1, 1);
    // scale to size
    t.width = width;
    t.height = height;
    return t;
  }

  public static function fromBitmap(bmp:hxd.BitmapData):Tile
  {
    var tex = h3d.mat.Texture.fromBitmap(bmp);
    return new Tile(tex, 0, 0, bmp.width, bmp.height);
  }

  public static function autoCut(bmp:hxd.BitmapData, width:Int, ?height:Int):{main:Tile, tiles:Array<Array<Tile>>}
  {
    #if js
    bmp.lock();
    #end
    if (height == null) height = width;
    var colorBG = bmp.getPixel(bmp.width - 1, bmp.height - 1);
    var tl = new Array();
    var w = 1, h = 1;
    while (w < bmp.width)
      w <<= 1;
    while (h < bmp.height)
      h <<= 1;
    var tex = new h3d.mat.Texture(w, h);
    for (y in 0...Std.int(bmp.height / height))
    {
      var a = [];
      tl[y] = a;
      for (x in 0...Std.int(bmp.width / width))
      {
        var sz = isEmpty(bmp, x * width, y * height, width, height, colorBG);
        if (sz == null) break;
        a.push(new Tile(tex, x * width + sz.dx, y * height + sz.dy, sz.w, sz.h, sz.dx, sz.dy));
      }
    }
    #if js
    bmp.unlock();
    #end
    var main = new Tile(tex, 0, 0, bmp.width, bmp.height);
    main.upload(bmp);
    return {main: main, tiles: tl};
  }

  public static function fromTexture(t:h3d.mat.Texture):Tile
  {
    return new Tile(t, 0, 0, t.width, t.height);
  }

  public static function fromPixels(pixels:hxd.Pixels):Tile
  {
    var pix2 = pixels.makeSquare(true);
    var t = h3d.mat.Texture.fromPixels(pix2, h3d.mat.Texture.nativeFormat);
    if (pix2 != pixels) pix2.dispose();
    return new Tile(t, 0, 0, pixels.width, pixels.height);
  }

  static function isEmpty(b:hxd.BitmapData, px:Int, py:Int, width:Int, height:Int, bg:Int)
  {
    var empty = true;
    var xmin = width, ymin = height, xmax = 0, ymax = 0;
    for (x in 0...width)
      for (y in 0...height)
      {
        var color:Int = b.getPixel(x + px, y + py);
        if (color & 0xFF000000 == 0)
        {
          if (color != 0) b.setPixel(x + px, y + py, 0);
          continue;
        }
        if (color != bg)
        {
          empty = false;
          if (x < xmin) xmin = x;
          if (y < ymin) ymin = y;
          if (x > xmax) xmax = x;
          if (y > ymax) ymax = y;
        }
        if (color == bg && color != 0) b.setPixel(x + px, y + py, 0);
      }
    return empty ? null :
      {
        dx: xmin,
        dy: ymin,
        w: xmax - xmin + 1,
        h: ymax - ymin + 1
      };
  }
}
