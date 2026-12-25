package funkin.game.notes;

import funkin.data.SongData.SongNoteData;
import funkin.graphics.Sprite;
import funkin.graphics.Animation;
import funkin.game.notes.notestyles.NoteStyle;
import funkin.data.NoteStyleHandler;

/**
 * The moving notes that the player must hit.
 */
class NoteSplash extends Sprite
{
  public var noteStyleId(default, set):String = 'funkin';

  function set_noteStyleId(value:String):String
  {
    noteStyleId = value;
    noteStyle.constructNoteSplash(this, direction);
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

    playAnim('splash' + Std.string(Random.int(1, animations.length)));
  }

  public function reset(noteStyleId:String = 'funkin', ?dir:Int):Void
  {
    direction = dir ?? 0;
    this.noteStyleId = noteStyleId;
    playAnim('splash' + Std.string(Random.int(1, animations.length)));
  }

  public function onAnimFinish(anim:Animation):Void
  {
    active = false;
  }
}
