package funkin.macro;

import haxe.macro.Expr;
import haxe.macro.Expr.Field;
import haxe.macro.Context;

class CacheMacro
{
  public static macro function buildTile():Array<Field>
  {
    var fields:Array<Field> = Context.getBuildFields();

    addExprToConstructor(fields, macro funkin.Cache.tiles.all.push(this));

    return fields;
  }

  public static macro function buildSound():Array<Field>
  {
    var fields:Array<Field> = Context.getBuildFields();

    addExprToConstructor(fields, macro funkin.Cache.ma_sounds.push(this));

    return fields;
  }

  public static macro function buildTexture():Array<Field>
  {
    var fields:Array<Field> = Context.getBuildFields();

    addExprToConstructor(fields, macro funkin.Cache.textures.all.push(this));

    return fields;
  }

  static function addExprToConstructor(fields:Array<Field>, expr:Expr):Void
  {
    for (field in fields)
    {
      if (field.name == 'new')
      {
        switch (field.kind)
        {
          case FFun(fn):
            fn.expr = macro
              {
                $expr;
                ${fn.expr};
              }
          default:
        }
      }
    }
  }
}
