package funkin.game.notes;

import funkin.graphics.Animation;
import funkin.data.SongData.SongNoteData;
import funkin.graphics.Sprite;
import funkin.game.notes.notestyles.NoteStyle;
import funkin.data.NoteStyleHandler;

/**
 * The sprite that covers the hold notes being cut off.
 */
class HoldCover extends Sprite
{
  public var time:Float;

  public var noteStyleId(default, set):String = 'funkin';

  function set_noteStyleId(value:String):String
  {
    noteStyleId = value;
    var anim = curAnim?.name;
    noteStyle.constructHoldCover(this, direction);
    if (anim != null) playAnim(anim);
    return noteStyleId;
  }

  public var noteStyle(get, never):NoteStyle;

  function get_noteStyle():NoteStyle
  {
    return NoteStyleHandler.noteStyles[noteStyleId];
  }

  public var direction:Int = 0;

  public function new(?parent:h2d.Object, noteStyleId:String = 'funkin', ?dir:Int)
  {
    super(parent);

    onAnimationFinished = onAnimFinish;

    direction = dir ?? 0;
    this.noteStyleId = noteStyleId;
    playAnim('start');
  }

  public function reset(noteStyleId:String = 'funkin', ?dir:Int):Void
  {
    direction = dir ?? 0;
    this.noteStyleId = noteStyleId;
    playAnim('start');
  }

  public function onAnimFinish(anim:Animation):Void
  {
    if (anim.name == 'end') active = false;
  }
}
