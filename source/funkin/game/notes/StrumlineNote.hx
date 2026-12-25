package funkin.game.notes;

import funkin.graphics.Tile;
import h2d.RenderContext;
import funkin.graphics.Sprite;
import funkin.game.notes.notestyles.NoteStyle;
import funkin.data.NoteStyleHandler;

/**
 * The static notes of a strumline that
 * mark when to hit the moving arrows.
 */
class StrumlineNote extends Sprite
{
  public var noteStyleId(default, set):String = 'funkin';

  function set_noteStyleId(value:String):String
  {
    noteStyleId = value;
    noteStyle.constructStrumNote(this, direction);
    return noteStyleId;
  }

  public var noteStyle(get, never):NoteStyle;

  function get_noteStyle():NoteStyle
  {
    return NoteStyleHandler.noteStyles[noteStyleId];
  }

  public var direction:Int = 0;

  static final CONFIRM_HOLD_TIME:Float = 0.15;

  var confirmHoldTimer:Float = -1;

  public var isPlayer:Bool = false;

  public function new(?parent:h2d.Object, noteStyleId:String = 'funkin', dir:Int = 0)
  {
    super(parent);

    this.noteStyleId = noteStyleId;

    direction = dir;
    noteStyle.constructStrumNote(this, direction);
  }

  override function sync(ctx:h2d.RenderContext)
  {
    super.sync(ctx);

    if (confirmHoldTimer >= 0)
    {
      confirmHoldTimer += dt;

      // Ensure the opponent stops holding the key after a certain amount of time.
      if (confirmHoldTimer >= CONFIRM_HOLD_TIME)
      {
        confirmHoldTimer = -1;
        playStatic();
      }
    }
  }

  public function playStatic():Void
  {
    playAnim('idle');
    confirmHoldTimer = -1;
  }

  public function playConfirm():Void
  {
    playAnim('confirm');
    confirmHoldTimer = isPlayer ? -1 : 0;
  }

  public function playPress():Void
  {
    playAnim('press');
    confirmHoldTimer = -1;
  }

  override function set_tile(t:Tile):Tile
  {
    t.dx = centerX - t.width / 2;
    t.dy = centerY - t.height / 2;
    if (curAnim != null)
    {
      t.dx += curAnim.offsets[0];
      t.dy += curAnim.offsets[1];
    }

    return super.set_tile(t);
  }
}
