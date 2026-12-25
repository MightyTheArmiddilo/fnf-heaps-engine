package funkin.game.scoring;

import funkin.graphics.Sprite;
import funkin.data.NoteStyleHandler;
import funkin.game.notes.notestyles.NoteStyle;
import h2d.Object;

class Judgement extends Sprite
{
  public var judgementName:String;

  public var noteStyleId(default, set):String = 'funkin';

  function set_noteStyleId(value:String):String
  {
    noteStyleId = value;
    noteStyle.constructJudgment(this, judgementName);
    return noteStyleId;
  }

  public var noteStyle(get, never):NoteStyle;

  function get_noteStyle():NoteStyle
  {
    return NoteStyleHandler.noteStyles[noteStyleId];
  }

  public var yVelocity:Float;
  public var xVelocity:Float;
  public var yDrag:Float;
  public var xDrag:Float;
  public var speed:Float;
  public var fade:Float;

  public function new(?parent:Object, judgement:String, noteStyleId:String = 'funkin')
  {
    super(parent);

    yVelocity = Random.float(-78, -38);
    xVelocity = Random.float(-4, 4);
    yDrag = -yVelocity - 10;
    xDrag = xVelocity / -3;
    speed = 6;
    fade = 0.35;

    judgementName = judgement;

    this.noteStyleId = noteStyleId;
  }

  public function reset(judgement:String, noteStyleId:String = 'funkin')
  {
    yVelocity = Random.float(-78, -38);
    xVelocity = Random.float(-4, 4);
    yDrag = -yVelocity - 10;
    xDrag = xVelocity / -3;
    speed = 6;
    fade = 0.35;
    alpha = 1;

    judgementName = judgement;

    this.noteStyleId = noteStyleId;
  }

  override function sync(ctx:h2d.RenderContext)
  {
    super.sync(ctx);

    y += yVelocity * dt * speed;
    yVelocity += yDrag * dt * speed;

    x += xVelocity * dt * speed;
    xVelocity += xDrag * dt * speed;

    alpha -= fade * dt * speed;
    if (alpha <= 0) active = false;
  }
}
