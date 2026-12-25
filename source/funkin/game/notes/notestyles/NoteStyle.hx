package funkin.game.notes.notestyles;

import haxe.display.JsonModuleTypes.JsonTypePathWithParams;
import funkin.graphics.Tile;
import funkin.data.NoteStyleData;
import funkin.graphics.Sprite;
import funkin.util.animation.AnimationUtil;

/**
 * A class for handling a note style,
 * including functions for providing
 * note style components.
 */
class NoteStyle
{
  public final id:String;

  public final data:NoteStyleData;

  public function new(id:String, data:NoteStyleData)
  {
    this.id = id;
    this.data = data;
  }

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

    note.addAnimation(AnimationUtil.animationFromData('idle', dirData.idle, xml, png));
    note.addAnimation(AnimationUtil.animationFromData('press', dirData.press, xml, png));
    note.addAnimation(AnimationUtil.animationFromData('confirm', dirData.confirm, xml, png));
    note.addAnimation(AnimationUtil.animationFromData('confirmHold', dirData.confirmHold, xml, png));

    note.smooth = !data.pixel;
    if (data.assets.strum.scale == null) data.assets.strum.scale = [1.0, 1.0];
    note.scaleX = data.assets.strum.scale[0];
    note.scaleY = data.assets.strum.scale[1];

    return note;
  }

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
    note.addAnimation(AnimationUtil.animationFromData('idle', dirData, xml, png));

    note.smooth = !data.pixel;
    if (data.assets.note.scale == null) data.assets.note.scale = [1.0, 1.0];
    note.scaleX = data.assets.note.scale[0] ?? 1;
    note.scaleY = data.assets.note.scale[1] ?? 1;

    return note;
  }

  public function constructHoldNote(note:HoldNote, dir:Int):HoldNote
  {
    note.clearAnimations();
    note.animated = false;

    var path = data.assets.hold.assetPath;
    var png = '$path.png';
    var fullTile = Tile.fromh2d(hxd.Res.load(png).toTile());
    note.smooth = !data.pixel;
    if (data.assets.hold.scale == null) data.assets.hold.scale = [1.0, 1.0];
    var width = fullTile.width / 8;
    var height = fullTile.height;
    note.graphicWidth = width * data.assets.hold.scale[0] ?? 1.0;
    note.graphicHeight = height * data.assets.hold.scale[1] ?? 1.0;
    @:privateAccess
    {
      note.hold = fullTile.sub((width * 2) * dir, 0, width, fullTile.height);
      note.end = fullTile.sub((width * 2) * dir + width, 0, width, fullTile.height * (data.pixel ? 1 : 0.9));
    }

    return note;
  }

  public function constructHoldCover(cover:Sprite, dir:Int):Sprite
  {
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

    var anim = AnimationUtil.animationFromData('start', dirData.start, xml, png);
    anim.offsets[0] += data.assets.holdCover?.offsets[0];
    anim.offsets[1] += data.assets.holdCover?.offsets[1];
    cover.addAnimation(anim);

    var anim = AnimationUtil.animationFromData('hold', dirData.hold, xml, png);
    anim.offsets[0] += data.assets.holdCover?.offsets[0];
    anim.offsets[1] += data.assets.holdCover?.offsets[1];
    cover.addAnimation(anim);

    var anim = AnimationUtil.animationFromData('end', dirData.end, xml, png);
    anim.offsets[0] += data.assets.holdCover?.offsets[0];
    anim.offsets[1] += data.assets.holdCover?.offsets[1];
    cover.addAnimation(anim);

    cover.smooth = !data.pixel;
    if (data.assets.holdCover.scale == null) data.assets.holdCover.scale = [1.0, 1.0];
    cover.scaleX = data.assets.holdCover.scale[0] ?? 1;
    cover.scaleY = data.assets.holdCover.scale[1] ?? 1;

    return cover;
  }

  public function constructJudgment(judgement:Sprite, name:String):Sprite
  {
    judgement.clearAnimations();

    var jData = getJudgement(name);

    if (jData != null)
    {
      var path = jData.data.assetPath;
      var png = '$path.png';
      judgement.loadFromImage(png);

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
      judgement.tile = Tile.fromh2d(h2d.Tile.fromColor(0xFFFFFFFF, 1, 1, 0));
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

  public function constructNumber(number:Sprite, num:String):Sprite
  {
    number.clearAnimations();

    var nData = getNumber(num);

    if (nData != null)
    {
      var path = nData.assetPath;
      var png = '$path.png';
      number.loadFromImage(png);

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

    for (i in 0...splashData?.length)
    {
      var anim = AnimationUtil.animationFromData('splash' + Std.string(i + 1), splashData[i], xml, png);
      anim.offsets[0] = anim.offsets[0] + (data.assets.noteSplashes?.offsets[0] ?? 0);
      anim.offsets[1] = anim.offsets[1] + (data.assets.noteSplashes?.offsets[1] ?? 0);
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

  public function toString():String
  {
    return 'NoteStyle<$id>';
  }
}
