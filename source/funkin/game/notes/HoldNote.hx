package funkin.game.notes;

import h2d.RenderContext;
import funkin.graphics.Tile;
import funkin.data.SongData.SongNoteData;
import funkin.graphics.Sprite;
import funkin.game.notes.notestyles.NoteStyle;
import funkin.data.NoteStyleHandler;

/**
 * The hold note connected to a note that the player must hold on.
 */
class HoldNote extends Sprite
{
  public var time:Float;

  public var noteStyleId(default, set):String = 'funkin';

  @:access(h2d.Tile)
  function set_noteStyleId(value:String):String
  {
    noteStyleId = value;
    noteStyle.constructHoldNote(this, direction);
    return noteStyleId;
  }

  public var noteStyle(get, never):NoteStyle;

  function get_noteStyle():NoteStyle
  {
    return NoteStyleHandler.noteStyles[noteStyleId];
  }

  public var direction:Int = 0;
  public var length:Float = 0;
  public var fullLength:Float = 0;
  public var speed:Float = 1;

  public var graphicWidth:Float = 0;
  public var graphicHeight:Float = 0;
  public var bottomClip:Float = 0.9;

  public var endOffset:Float = 0.5;

  public var note:Note;

  public var cover:HoldCover;

  public var missed:Bool = false;

  var hold:Tile;
  var end:Tile;

  public function new(?parent:h2d.Object, noteStyleId:String = 'funkin', ?data:SongNoteData)
  {
    super(parent);

    animated = false;
    direction = data?.dir ?? 0;
    time = data?.time ?? 0;
    length = data?.length ?? 1000;
    fullLength = data?.length ?? 1000;
    this.noteStyleId = noteStyleId;
  }

  public function reset(noteStyleId:String = 'funkin', ?data:SongNoteData):Void
  {
    missed = false;
    direction = data?.dir ?? 0;
    time = data?.time ?? 0;
    length = data?.length ?? 1000;
    fullLength = data?.length ?? 1000;
    this.noteStyleId = noteStyleId;
  }

  @:access(h2d.Tile)
  override function draw(ctx:RenderContext)
  {
    if (length <= 0) return;

    width = graphicWidth;
    height = length * Constants.PIXELS_PER_MS * speed;

    var endHeight = graphicHeight * bottomClip * endOffset;
    var mainHeight = height - endHeight;

    hold.scaleToSize(width, Math.max(0, mainHeight));
    end.scaleToSize(width, graphicHeight);

    end.yFlip = hold.yFlip = Preferences.downscroll;

    hold.dy = Preferences.downscroll ? -hold.height : 0;
    end.dy = Preferences.downscroll ? hold.dy - end.height : hold.height;

    /*hold.u = (direction * 2) / 8;
      hold.u2 = (direction * 2 + 1) / 8;

      end.u = (direction * 2 + 1) / 8;
      end.u2 = (direction * 2 + 2) / 8;
      end.v = bottomClip;
      end.v2 = bottomClip; */

    end.v2 = endOffset * ((-bottomClip + endOffset) + (endHeight - Math.min(height, endHeight)) / endHeight);

    ctx.drawTile(this, hold);
    ctx.drawTile(this, end);
  }
}
