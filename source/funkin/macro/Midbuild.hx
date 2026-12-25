package funkin.macro;

import sys.io.File;
import sys.FileSystem;
import haxe.macro.Type;
import haxe.macro.Context;

class Midbuild
{
  #if macro
  static final shared:Array<String> = ['funkin', 'h2d', 'h3d', 'hxd', 'kinetic', 'Main', 'HLApi', 'domkit'];

  static function run():Void
  {
    Context.onGenerate(midbuild);
  }

  static function midbuild(types:Array<Type>):Void
  {
    var paths = [];
    for (type in types)
      switch (type)
      {
        case TInst(c, params):
          if (!shared.contains(c.get().pack.concat([c.get().name])[0])) continue;
          c.get().meta.add(':virtual', [], Context.currentPos());
          paths.push(c.get().pack.concat([c.get().name]).join('.'));
        case TEnum(c, params):
          if (!shared.contains(c.get().pack.concat([c.get().name])[0])) continue;
          c.get().meta.add(':virtual', [], Context.currentPos());
          paths.push(c.get().pack.concat([c.get().name]).join('.'));
        default:
      }

    if (!FileSystem.exists('sdk')) FileSystem.createDirectory('sdk');
    File.saveContent('sdk/export_classes.info', paths.join('\n'));
  }
  #end
}
