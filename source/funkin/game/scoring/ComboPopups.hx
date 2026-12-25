package funkin.game.scoring;

import funkin.graphics.Tile;
import funkin.graphics.Sprite;
import funkin.graphics.PoolObject;
import funkin.util.NumberUtil;
import h2d.Object;
import funkin.data.NoteStyleHandler;
import funkin.game.notes.notestyles.NoteStyle;

class ComboPopups extends Object
{
  public var judgements:PoolObject;

  public var numbers:PoolObject;

  public var maxPopups:Int = 8;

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

  public function new(?parent:Object, noteStyleId:String = 'funkin', maxPopups:Int = 8)
  {
    super(parent);

    numbers = new PoolObject(this);

    judgements = new PoolObject(this);

    this.noteStyleId = noteStyleId;

    this.maxPopups = maxPopups;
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
    var j = constructJudgement(judgement);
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
        var n = constructCombo(arr[i]);
        n.x = ((36 * i) - xOffset) + Random.float(-0.4, 0.4);
        n.y = 85 + Random.float(-0.4, 0.4);
        n;
      }
    ];

    return r;
  }

  public function constructJudgement(judgement:String):Judgement
  {
    var judge:Judgement;
    var al = judgements.findInactive();
    if (al != null)
    {
      judge = cast al;
      judge.reset(judgement, noteStyleId);
    }
    else
    {
      judge = new Judgement(judgements, judgement, noteStyleId);
    }

    judge.active = true;

    return judge;
  }

  public function constructCombo(num:String):ComboNumber
  {
    var number:ComboNumber;
    var al = numbers.findInactive();
    if (al != null)
    {
      number = cast al;
      number.reset(num, noteStyleId);
    }
    else
    {
      number = new ComboNumber(numbers, num, noteStyleId);
    }

    number.active = true;

    return number;
  }

  public function play(judgement:String, combo:Int):Void
  {
    if (judgements.findAllActive([for (i in judgements.children) cast(i, Sprite)]).length > maxPopups)
    {
      var str = Std.string(combo);
      if (str.length == 1) str = '00$str';
      if (str.length == 2) str = '0$str';
      var la = findLeastAlpha(judgements.children);
      if (la != null) la.active = false;
      judgements.children.remove(la);
      judgements.children.push(la);
      for (_ in 0...str.length)
      {
        var la = findLeastAlpha(numbers.children);
        if (la != null) la.active = false;
        numbers.children.remove(la);
        numbers.children.push(la);
      }
    }
    playJudgement(judgement);
    playCombo(combo);
  }

  public function findLeastAlpha(arr:Array<Object>):Null<Sprite>
  {
    var least:Object = null;
    for (i in arr)
    {
      if (i != null) if (i.alpha < least?.alpha ?? 1) least = i;
    }

    return cast least;
  }

  override function sync(ctx:h2d.RenderContext)
  {
    super.sync(ctx);
  }
}

enum ComboAlignment
{
  Left;
  Center;
  Right;
}
