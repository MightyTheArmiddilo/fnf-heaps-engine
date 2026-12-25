package funkin.graphics;

import h2d.Object;

class PoolObject extends Object
{
  override function sync(ctx:h2d.RenderContext)
  {
    var changed = posChanged;
    if (changed)
    {
      calcAbsPos();
      posChanged = false;
    }

    lastFrame = ctx.frame;
    var p = 0, len = children.length;
    while (p < len)
    {
      var c = children[p];
      if (c == null) break;
      if (c is Sprite && cast(c, Sprite).active)
      {
        if (c.lastFrame != ctx.frame)
        {
          if (changed) c.posChanged = true;
          c.sync(ctx);
        }
      }
      // if the object was removed, let's restart again.
      // our lastFrame ensure that no object will get synched twice
      if (children[p] != c)
      {
        p = 0;
        len = children.length;
      }
      else
        p++;
    }
  }

  public function findActive():Sprite
  {
    return find(obj -> return (obj is Sprite && cast(obj, Sprite).active) ? cast(obj, Sprite) : null);
  }

  public function findAllActive(arr:Array<Sprite>):Array<Sprite>
  {
    return findAll(obj -> return (obj is Sprite && cast(obj, Sprite).active) ? cast(obj, Sprite) : null, arr);
  }

  public function findInactive():Sprite
  {
    return find(obj -> return (obj is Sprite && !cast(obj, Sprite).active) ? cast(obj, Sprite) : null);
  }

  public function findAllInactive(arr:Array<Sprite>):Array<Sprite>
  {
    return findAll(obj -> return (obj is Sprite && !cast(obj, Sprite).active) ? cast(obj, Sprite) : null, arr);
  }

  public function findVisible():Sprite
  {
    return find(obj -> return (obj is Sprite && cast(obj, Sprite).active) ? cast(obj, Sprite) : null);
  }

  public function findAllVisible(arr:Array<Sprite>):Array<Sprite>
  {
    return findAll(obj -> return (obj is Sprite && cast(obj, Sprite).active) ? cast(obj, Sprite) : null, arr);
  }

  public function findInvisible():Sprite
  {
    return find(obj -> return (obj is Sprite && !cast(obj, Sprite).active) ? cast(obj, Sprite) : null);
  }

  public function findAllInvisible(arr:Array<Sprite>):Array<Sprite>
  {
    return findAll(obj -> return (obj is Sprite && !cast(obj, Sprite).active) ? cast(obj, Sprite) : null, arr);
  }
}
