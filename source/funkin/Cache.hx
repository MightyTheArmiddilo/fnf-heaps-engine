package funkin;

class Cache
{
  public static var tiles:Array<h2d.Tile> = [];
  public static var animations:Array<funkin.graphics.Animation> = [];
  public static var ma_sounds:Array<miniaudio.Miniaudio.Sound> = [];
  public static var sounds:Array<funkin.audio.Sound> = [];

  public static function cleanup()
  {
    cleanupTiles();
    cleanupAnimations();
    cleanupSounds();
    cleanupMASounds();
  }

  public static function cleanupTiles()
  {
    for (tile in tiles)
    {
      if (tile == null) continue;
      if (!tile.isDisposed()) tile.dispose();
      tile = null;
    }

    tiles = [];
  }

  public static function cleanupAnimations()
  {
    for (anim in animations)
    {
      if (anim == null) continue;
      anim.dispose();
      anim = null;
    }

    animations = [];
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

  public static function cleanupSounds()
  {
    for (sound in sounds)
    {
      if (sound == null) continue;
      sound.dispose();
      sound = null;
    }

    sounds = [];
  }
}
