package funkin.game.notes.notestyles;

import funkin.graphics.Animation;
import funkin.graphics.Tile;
import funkin.data.NoteStyleData;
import funkin.graphics.Sprite;
import funkin.util.animation.AnimationUtil;

/**
 * A class for handling a NoteStyle,
 * including functions for providing
 * note style components.
 */
class NoteStyle
{
  /**
   * The identifier for this NoteStyle.
   */
  public final id:String;

  /**
   * The NoteStyleData for this NoteStyle.
   */
  public final data:NoteStyleData;

  /**
   * Whether or not this NoteStyle already cached its assets.
   */
  public var cachedAssets:Bool = false;

  public function new(id:String, data:NoteStyleData)
  {
    this.id = id;
    this.data = data;
  }

  /**
   * Registers all tiles and animations associated with this NoteStyle 
   * that aren't already cached in `Cache`.
   */
  public function cacheAssets():Void
  {
    var dummy = new Sprite();
    var dummyHold = new HoldNote();

    for (i in 0...4)
    {
      constructStrumNote(dummy, i);
      constructNote(dummy, i);
      constructHoldCover(dummy, i);
      constructNoteSplash(dummy, i);
      constructHoldNote(dummyHold, i);
    }

    for (i in 0...10)
    {
      constructNumber(dummy, '$i');
    }

    for (i in 0...data.assets.combo.judgements.length)
    {
      constructJudgment(dummy, data.assets.combo.judgements[i].id);
    }

    dummy = null;
    dummyHold = null;

    cachedAssets = true;
  }

  /**
   * Makes this NoteStyle believe it hasn't cached its assets.
   */
  public function cleanup()
  {
    cachedAssets = false;
  }

  /**
   * Constructs a strumline note from a sprite using this NoteStyle.
   *
   * @param note The sprite to modify.
   * @param dir The direction of the note.
   * @return The constructed strumline note.
   */
  public function constructStrumNote(note:Sprite, dir:Int):Sprite
  {
    note.clearAnimations();

    var dirData = switch (dir)
    {
      case 0:
        data.assets.strum.data.left;
      case 1:
        data.assets.strum.data.down;
      case 2:
        data.assets.strum.data.up;
      case 3:
        data.assets.strum.data.right;
      default:
        data.assets.strum.data.left;
    };

    var path = data.assets.strum.assetPath;
    var xml = '$path.xml';
    var png = '$path.png';

    var anim:Animation;
    var key = buildAssetKey('idle:strum$dir');
    if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
    else
    {
      anim = AnimationUtil.animationFromData('idle', dirData.idle, xml, png);
      Cache.animations.add(anim, key);
    }
    note.addAnimation(anim);

    var anim:Animation;
    var key = buildAssetKey('press:strum$dir');
    if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
    else
    {
      anim = AnimationUtil.animationFromData('press', dirData.press, xml, png);
      Cache.animations.add(anim, key);
    }
    note.addAnimation(anim);

    var anim:Animation;
    var key = buildAssetKey('confirm:strum$dir');
    if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
    else
    {
      anim = AnimationUtil.animationFromData('confirm', dirData.confirm, xml, png);
      Cache.animations.add(anim, key);
    }
    note.addAnimation(anim);

    var anim:Animation;
    var key = buildAssetKey('confirmHold:strum$dir');
    if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
    else
    {
      anim = AnimationUtil.animationFromData('confirmHold', dirData.confirmHold, xml, png);
      Cache.animations.add(anim, key);
    }
    note.addAnimation(anim);

    note.smooth = !data.pixel;
    if (data.assets.strum.scale == null) data.assets.strum.scale = [1.0, 1.0];
    note.scaleX = data.assets.strum.scale[0];
    note.scaleY = data.assets.strum.scale[1];

    return note;
  }

  /**
   * Constructs a note from a sprite using this NoteStyle.
   *
   * @param note The sprite to modify.
   * @param dir The direction of the note.
   * @return The constructed note.
   */
  public function constructNote(note:Sprite, dir:Int):Sprite
  {
    note.clearAnimations();

    var dirData = switch (dir)
    {
      case 0:
        data.assets.note.data.left;
      case 1:
        data.assets.note.data.down;
      case 2:
        data.assets.note.data.up;
      case 3:
        data.assets.note.data.right;
      default:
        data.assets.note.data.left;
    };

    var path = data.assets.note.assetPath;
    var xml = '$path.xml';
    var png = '$path.png';
    var anim:Animation;
    var key = buildAssetKey('idle:note$dir');
    if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
    else
    {
      anim = AnimationUtil.animationFromData('idle', dirData, xml, png);
      Cache.animations.add(anim, key);
    }
    note.addAnimation(anim);

    note.smooth = !data.pixel;
    if (data.assets.note.scale == null) data.assets.note.scale = [1.0, 1.0];
    note.scaleX = data.assets.note.scale[0] ?? 1;
    note.scaleY = data.assets.note.scale[1] ?? 1;

    return note;
  }

  /**
   * Constructs a hold note from a sprite using this NoteStyle.
   *
   * @param note The sprite to modify.
   * @param dir The direction of the note.
   * @return The constructed hold note.
   */
  public function constructHoldNote(note:HoldNote, dir:Int):HoldNote
  {
    note.clearAnimations();
    note.animated = false;

    var path = data.assets.hold.assetPath;
    var png = '$path.png';
    var fullTile:Tile;
    if (Cache.tiles.exists(png)) fullTile = Tile.fromh2d(Cache.tiles.get(png));
    else
    {
      fullTile = Tile.fromh2d(hxd.Res.load(png).toTile());
      Cache.tiles.add(fullTile, png);
    }
    note.smooth = !data.pixel;
    if (data.assets.hold.scale == null) data.assets.hold.scale = [1.0, 1.0];
    var width = fullTile.width / 8;
    var height = fullTile.height;
    note.graphicWidth = width * data.assets.hold.scale[0] ?? 1.0;
    note.graphicHeight = height * data.assets.hold.scale[1] ?? 1.0;
    @:privateAccess
    {
      var key = '$png:hold$dir';
      if (Cache.tiles.exists(key)) note.hold = Cache.tiles.get(key);
      else
      {
        note.hold = fullTile.sub((width * 2) * dir, 0, width, fullTile.height);
        Cache.tiles.add(note.hold, key);
      }

      var key = '$png:end$dir';
      if (Cache.tiles.exists(key)) note.end = Cache.tiles.get(key);
      else
      {
        note.end = fullTile.sub((width * 2) * dir + width, 0, width, fullTile.height * (data.pixel ? 1 : 0.9));
        Cache.tiles.add(note.end, key);
      }
    }

    return note;
  }

  /**
   * Constructs a hold cover from a sprite using this NoteStyle.
   *
   * @param cover The sprite to modify.
   * @param dir The direction of the note.
   * @return The constructed hold cover.
   */
  public function constructHoldCover(cover:Sprite, dir:Int):Sprite
  {
    if (!data.assets.holdCover.data.enabled) return cover;

    cover.clearAnimations();

    var dirData = switch (dir)
    {
      case 0:
        data.assets.holdCover.data.left;
      case 1:
        data.assets.holdCover.data.down;
      case 2:
        data.assets.holdCover.data.up;
      case 3:
        data.assets.holdCover.data.right;
      default:
        data.assets.holdCover.data.left;
    };

    var path = dirData.assetPath ?? data.assets.holdCover.assetPath;
    var xml = '$path.xml';
    var png = '$path.png';

    data.assets.holdCover.offsets ??= [0, 0];

    var anim:Animation;
    var key = buildAssetKey('start:cover$dir');
    if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
    else
    {
      anim = AnimationUtil.animationFromData('start', dirData.start, xml, png);
      Cache.animations.add(anim, key);
      anim.offsets[0] += data.assets.holdCover?.offsets[0];
      anim.offsets[1] += data.assets.holdCover?.offsets[1];
    }
    cover.addAnimation(anim);

    var anim:Animation;
    var key = buildAssetKey('hold:cover$dir');
    if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
    else
    {
      anim = AnimationUtil.animationFromData('hold', dirData.hold, xml, png);
      Cache.animations.add(anim, key);
      anim.offsets[0] += data.assets.holdCover?.offsets[0];
      anim.offsets[1] += data.assets.holdCover?.offsets[1];
    }
    cover.addAnimation(anim);

    var anim:Animation;
    var key = buildAssetKey('end:cover$dir');
    if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
    else
    {
      anim = AnimationUtil.animationFromData('end', dirData.end, xml, png);
      Cache.animations.add(anim, key);
      anim.offsets[0] += data.assets.holdCover?.offsets[0];
      anim.offsets[1] += data.assets.holdCover?.offsets[1];
    }
    cover.addAnimation(anim);

    cover.smooth = !data.pixel;
    if (data.assets.holdCover.scale == null) data.assets.holdCover.scale = [1.0, 1.0];
    cover.scaleX = data.assets.holdCover.scale[0] ?? 1;
    cover.scaleY = data.assets.holdCover.scale[1] ?? 1;

    return cover;
  }

  /**
   * Constructs a judgement from a sprite using this NoteStyle.
   *
   * @param judgement The sprite to modify.
   * @param name The name of the judgement.
   * @return The constructed judgement.
   */
  public function constructJudgment(judgement:Sprite, name:String):Sprite
  {
    judgement.clearAnimations();

    var jData = getJudgement(name);

    if (jData != null)
    {
      var path = jData.data.assetPath;
      var png = '$path.png';
      if (Cache.tiles.exists(png)) judgement.tile = Cache.tiles.get(png);
      else
      {
        judgement.loadFromImage(png);
        Cache.tiles.add(judgement.tile, png);
      }

      judgement.smooth = !data.pixel;
      if (jData.data.scale == null) jData.data.scale = [1, 1];
      judgement.scaleX = jData.data.scale[0] ?? 1;
      judgement.scaleY = jData.data.scale[1] ?? 1;
      if (jData.data.offsets != null)
      {
        judgement.tile.dx = jData.data.offsets[0] ?? 0;
        judgement.tile.dy = jData.data.offsets[1] ?? 0;
      }
    }
    else
    {
      judgement.tile = h2d.Tile.fromColor(0xFFFFFFFF, 1, 1, 0);
    }

    return judgement;
  }

  function getJudgement(name:String):Null<NoteStyleJudgementData>
  {
    for (j in data.assets.combo.judgements)
    {
      if (j.id == name) return j;
    }
    return null;
  }

  /**
   * Constructs a combo number from a sprite using this NoteStyle.
   *
   * @param number The sprite to modify.
   * @param num The number to use.
   * @return The constructed combo number.
   */
  public function constructNumber(number:Sprite, num:String):Sprite
  {
    number.clearAnimations();

    var nData = getNumber(num);

    if (nData != null)
    {
      var path = nData.assetPath;
      var png = '$path.png';
      if (Cache.tiles.exists(png)) number.tile = Cache.tiles.get(png);
      else
      {
        number.loadFromImage(png);
        Cache.tiles.add(number.tile, png);
      }

      number.smooth = !data.pixel;
      if (nData.scale == null) nData.scale = [1, 1];
      number.scaleX = nData.scale[0] ?? 1;
      number.scaleY = nData.scale[1] ?? 1;
      if (nData.offsets != null)
      {
        number.tile.dx = nData.offsets[0] ?? 0;
        number.tile.dy = nData.offsets[1] ?? 0;
      }
    }
    else
    {
      number.tile = Tile.fromh2d(h2d.Tile.fromColor(0xFFFFFFFF, 1, 1, 0));
    }

    return number;
  }

  function getNumber(num:String):Null<NoteStyleAssetData<ComboNumberAssetData>>
  {
    return Reflect.field(data.assets.combo.numbers, 'num$num');
  }

  /**
   * Constructs a note splash from a sprite using this NoteStyle.
   *
   * @param note The sprite to modify.
   * @param splash The direction of the note.
   * @return The constructed note splash.
   */
  public function constructNoteSplash(splash:Sprite, dir:Int):Sprite
  {
    if (!data.assets.noteSplashes.data.enabled) return splash;

    splash.clearAnimations();

    var splashData = switch (dir)
    {
      case 0:
        data.assets.noteSplashes.data.left;
      case 1:
        data.assets.noteSplashes.data.down;
      case 2:
        data.assets.noteSplashes.data.up;
      case 3:
        data.assets.noteSplashes.data.right;
      default:
        data.assets.noteSplashes.data.left;
    };

    var path = data.assets.noteSplashes.assetPath;
    var xml = '$path.xml';
    var png = '$path.png';

    if (data.assets.noteSplashes?.offsets == null) data.assets.noteSplashes.offsets = [0, 0];
    if (data.assets.noteSplashes.scale == null) data.assets.noteSplashes.scale = [1, 1];

    for (i in 0...splashData?.length ?? 0)
    {
      var anim:Animation;
      var animName:String = 'splash' + Std.string(i + 1);
      var key = buildAssetKey('$animName:splash$dir');
      if (Cache.animations.exists(key)) anim = Cache.animations.get(key);
      else
      {
        anim = AnimationUtil.animationFromData(animName, splashData[i], xml, png);
        Cache.animations.add(anim, key);
        anim.offsets[0] = anim.offsets[0] + (data.assets.noteSplashes?.offsets[0] ?? 0);
        anim.offsets[1] = anim.offsets[1] + (data.assets.noteSplashes?.offsets[1] ?? 0);
      }
      var variance = data.assets.noteSplashes.data.framerateVariance;
      var fr = data.assets.noteSplashes.data.framerate < 1 ? anim.frameRate : data.assets.noteSplashes.data.framerate;
      anim.frameRate = fr + Random.int(-variance, variance);
      splash.addAnimation(anim);
    }

    splash.smooth = !data.pixel;
    splash.alpha = data.assets.noteSplashes?.alpha ?? 1;
    splash.scaleX = data.assets.noteSplashes?.scale[0] ?? 1;
    splash.scaleY = data.assets.noteSplashes?.scale[1] ?? 1;

    return splash;
  }

  public function buildAssetKey(key:String):String
  {
    return 'notestyle:$id:$key';
  }

  public function toString():String
  {
    return 'NoteStyle<$id>';
  }
}
