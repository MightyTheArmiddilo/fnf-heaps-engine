package funkin.game.scoring;

import funkin.graphics.Tile;
import funkin.graphics.Sprite;
import funkin.util.NumberUtil;
import h2d.Object;
import funkin.data.NoteStyleHandler;
import funkin.game.notes.notestyles.NoteStyle;

class ComboPopups extends Object
{
  public var judgements:Object;

  public var numbers:Object;

  public var alignment:ComboAlignment = Center;

  public var noteStyleId(default, set):String = 'funkin';

  function set_noteStyleId(value:String):String
  {
    noteStyleId = value;
    refreshNoteStyle();
    return noteStyleId;
  }

  public var noteStyle(get, never):NoteStyle;

  function get_noteStyle():NoteStyle
  {
    return NoteStyleHandler.noteStyles[noteStyleId];
  }

  public function new(?parent:Object, noteStyleId:String = 'funkin')
  {
    super(parent);

    numbers = new Object(this);

    judgements = new Object(this);

    this.noteStyleId = noteStyleId;
  }

  public function refreshNoteStyle():Void
  {
    for (j in judgements)
    {
      var castJ:Judgement = cast j;
      castJ.noteStyleId = noteStyleId;
    }

    for (n in numbers)
    {
      var castN:ComboNumber = cast n;
      castN.noteStyleId = noteStyleId;
    }
  }

  public function playJudgement(judgement:String):Judgement
  {
    var j = new Judgement(judgements, judgement, noteStyleId);
    var xOffset = switch (alignment)
    {
      case Left: 0;
      case Center: j.tile.width / -2 * j.scaleX;
      case Right: -j.tile.width * j.scaleX;
    };
    j.x = xOffset + Random.float(-0.4, 0.4);
    j.y = Random.float(-0.4, 0.4);
    return j;
  }

  public function playCombo(combo:Int):Array<ComboNumber>
  {
    var str = Std.string(combo);
    if (str.length == 1) str = '00$str';
    if (str.length == 2) str = '0$str';
    var arr = str.split('');

    var xOffset = switch (alignment)
    {
      case Left: 0;
      case Center: ((36 * (arr.length)) / 2);
      case Right: (36 * (arr.length));
    };

    var r = [
      for (i in 0...arr.length)
      {
        var n = new ComboNumber(numbers, arr[i], noteStyleId);
        n.x = ((36 * i) - xOffset) + Random.float(-0.4, 0.4);
        n.y = 85 + Random.float(-0.4, 0.4);
        n;
      }
    ];

    return r;
  }

  public function play(judgement:String, combo:Int):Void
  {
    playJudgement(judgement);
    playCombo(combo);
  }

  override function sync(ctx:h2d.RenderContext)
  {
    super.sync(ctx);

    var toRemove = [];

    for (j in judgements)
    {
      if (j.alpha <= 0)
      {
        toRemove.push(j);
        j = null;
      };
    }

    for (n in numbers)
    {
      if (n.alpha <= 0)
      {
        toRemove.push(n);
        n = null;
      };
    }

    for (r in toRemove)
      removeChild(r);
  }
}

enum ComboAlignment
{
  Left;
  Center;
  Right;
}
