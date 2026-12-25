package funkin.input;

class InputQueue
{
  var queue:Array<InputEvent>;

  public var length(get, never):Int;

  function get_length():Int
  {
    return queue?.length ?? 0;
  }

  public function new()
  {
    queue = [];
  }

  public function addEvent(key:Int, time:Null<Float>):Void
  {
    queue.push(new InputEvent(key, time));
  }

  public function getNextEvent():InputEvent
  {
    return queue.shift();
  }

  public function clear():Void
  {
    while (length > 0)
    {
      var e = getNextEvent();
      e = null;
    }
  }

  public function dispose():Void
  {
    clear();
    queue = null;
  }

  public inline function hasNext():Bool
  {
    return length > 0;
  }

  public inline function next():InputEvent
  {
    return getNextEvent();
  }
}

class InputEvent
{
  public var key:Int;
  public var time:Null<Float>;

  public function new(key:Int, time:Null<Float>)
  {
    this.key = key;
    this.time = time;
  }
}
