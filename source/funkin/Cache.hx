package funkin;

class Cache
{
  public static var tiles:CacheSet<h2d.Tile> = new CacheSet();
  public static var animations:CacheSet<funkin.graphics.Animation> = new CacheSet();
  public static var ma_sounds:Array<miniaudio.Miniaudio.Sound> = [];
  public static var sounds:CacheSet<funkin.audio.Sound> = new CacheSet();
  public static var textures:CacheSet<h3d.mat.Texture> = new CacheSet();

  public static function cleanup(permanent:Bool = false, all:Bool = false)
  {
    cleanupAnimations(permanent, all);
    cleanupSounds(permanent, all);
    if (all) cleanupMASounds();
    cleanupTiles(permanent, all);
    cleanupTextures(permanent, all);
  }

  public static function cleanupTiles(permanent:Bool = false, all:Bool = false)
  {
    tiles.cleanup(permanent, all);
  }

  public static function cleanupAnimations(permanent:Bool = false, all:Bool = false)
  {
    animations.cleanup(permanent, all);
  }

  public static function cleanupMASounds()
  {
    for (sound in ma_sounds)
    {
      if (sound == null) continue;
      sound.dispose();
      sound = null;
    }

    ma_sounds = [];
  }

  public static function cleanupSounds(permanent:Bool = false, all:Bool = false)
  {
    sounds.cleanup(permanent, all);
  }

  public static function cleanupTextures(permanent:Bool = false, all:Bool = false)
  {
    textures.cleanup(permanent, all);
  }
}

class CacheSet<T:Disposable>
{
  public var permanent:Map<String, T> = [];
  public var current:Map<String, T> = [];
  public var all:Array<T> = [];

  public function new() {}

  public function cleanup(permanent:Bool = false, all:Bool = false)
  {
    var disposed = [];

    for (entry in current.keys())
    {
      if (current[entry] is h2d.Tile && cast(current[entry], h2d.Tile).isDisposed()) continue;
      current[entry].dispose();
      current.remove(entry);
      disposed.push(current[entry]);
    }

    if (permanent)
    {
      for (entry in this.permanent.keys())
      {
        if (this.permanent[entry] is h2d.Tile && cast(this.permanent[entry], h2d.Tile).isDisposed()) continue;
        this.permanent[entry].dispose();
        this.permanent.remove(entry);
        disposed.push(this.permanent[entry]);
      }
    }

    if (all)
    {
      for (entry in this.all)
      {
        if (entry is h2d.Tile && cast(entry, h2d.Tile).isDisposed()) continue;
        entry.dispose();
      }

      this.all = [];
    }
    else
    {
      for (entry in disposed)
        this.all.remove(entry);
    }
  }

  public function add(entry:T, key:String, permanent:Bool = false):Void
  {
    if (permanent) this.permanent[key] = entry;
    else
      current[key] = entry;
  }

  public function get(key:String):Null<T>
  {
    if (current.exists(key)) return current[key];
    else if (permanent.exists(key)) return permanent[key];
    else
      return null;
  }

  public function exists(key:String):Bool
  {
    return current.exists(key) || permanent.exists(key);
  }
}

typedef Disposable =
{
  function dispose():Void;
}
