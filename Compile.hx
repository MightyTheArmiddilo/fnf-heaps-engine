package;

import sys.io.File;

using util.AnsiUtil;
using StringTools;

class Compile
{
  static var buildArgs:Array<String> = [];
  static var dumpArgs:Array<String> = [];

  static var params:CompileParams;

  static final releaseArgs:Array<String> = ['r', 'release', '-r', '--r', '-release', '--release'];
  static final quietArgs:Array<String> = ['q', 'quiet', '-q', '--q', '-quiet', '--quiet'];
  static final skipArgs:Array<String> = ['s', 'skip', '-s', '--s', '-skip', '--skip'];

  static function main():Void
  {
    var passedArgs = Sys.args();

    params = {};

    setupLibraries();

    setupDefines();

    addClassPath('source');

    while (passedArgs.length > 0)
    {
      var arg = passedArgs.shift();

      if (arg.startsWith('-D'))
      {
        if (arg.length == 2)
        {
          var def = passedArgs.shift();
          if (def.startsWith('NO')) setHaxeDefine(arg.substring(2), false);
          else if (def.contains('='))
          {
            var sides = arg.split('=');
            setHaxeDefine(sides[0].substring(2), true, sides[1]);
          }
          else
            setHaxeDefine(def.substring(2));
        }
        else if (arg.startsWith('-DNO')) setHaxeDefine(arg.substring(4), false);
        else if (arg.contains('='))
        {
          var sides = arg.split('=');
          setHaxeDefine(sides[0].substring(2), null, sides[1]);
        }
        else
          setHaxeDefine(arg.substring(2));
      }
      else if (arg == '-lib')
      {
        var lib = passedArgs.shift();
        addHaxeLibrary(lib);
      }
      else if (arg == '--macro')
      {
        var macroNCheese = passedArgs.shift();
        addHaxeMacro(macroNCheese);
      }
      else if (arg == '-cp')
      {
        var haaaankDontAbbreviateClassPath = passedArgs.shift();
        addClassPath(haaaankDontAbbreviateClassPath);
      }
      else if (arg == '--dump')
      {
        params.dump = true;
      }
      else if (arg == '--plugin')
      {
        params.plugin = true;
        addHaxeMacro('excludeFile(\'sdk/export_classes.info\')');
        setHaxeDefine('plugin');
      }
      else if (arg == '-o')
      {
        setHLCompilePath(passedArgs.shift());
      }
      else if (arg == '--main')
      {
        setHaxeMain(passedArgs.shift());
      }
      else if (arg == '--platform' || arg == '-p')
      {
        setPlatform(passedArgs.shift());
      }
      else if (arg == '--xml')
      {
        if (params.compilePath != null) params.compilePath.comp = 'xml';
      }
      else if (releaseArgs.contains(arg))
      {
        params.debug = false;
      }
      else if (quietArgs.contains(arg))
      {
        params.launch = false;
      }
      else if (skipArgs.contains(arg))
      {
        params.compile = false;
      }
    }

    if (params.main == null) setHaxeMain('Main');

    var compilePath = params.debug ? 'export/windows/debug/bin/Main.hl' : 'export/windows/release/c/Main.c';
    if (params.compilePath == null) setHLCompilePath(compilePath);

    addHaxeMacro('funkin.macro.Prebuild.run()', false);
    if (!params.plugin) addHaxeMacro('funkin.macro.Midbuild.run()');
    addHaxeMacro('funkin.macro.Postbuild.run()', false);

    addHaxeMacro('addMetadata(\'@:build(funkin.macro.CacheMacro.buildTile())\', \'h2d.Tile\')');
    addHaxeMacro('addMetadata(\'@:build(funkin.macro.CacheMacro.buildSound())\', \'miniaudio.Miniaudio.Sound\')');
    addHaxeMacro('addMetadata(\'@:build(funkin.macro.CacheMacro.buildTexture())\', \'h3d.mat.Texture\')');

    addHaxeMacro('include(\'funkin.game.scoring.builtin\')');

    for (i in params.libraries)
      buildArgs = buildArgs.concat(i.toArgs());
    buildArgs = buildArgs.concat(params.main.toArgs());
    buildArgs = buildArgs.concat(params.compilePath.toArgs());
    for (i in params.classPaths)
      buildArgs = buildArgs.concat(i.toArgs());
    for (i in params.macros)
      buildArgs = buildArgs.concat(i.toArgs());
    for (i in params.defines)
      buildArgs = buildArgs.concat(i.toArgs());
    for (i in params.params)
      buildArgs = buildArgs.concat(i.toArgs());

    if (params.debug) info('Compiling debug build...');
    else
      info('Compiling release build...');

    if (params.dump)
    {
      dumpArgs = dumpArgs.concat([for (i in params.libraries) i.toString()]);
      dumpArgs.push(params.main.toString());
      dumpArgs.push(params.compilePath.toString());
      dumpArgs = dumpArgs.concat([for (i in params.classPaths) i.toString()]);
      dumpArgs = dumpArgs.concat({var a = [for (i in params.macros) i.dump ? i.toString() : null]; while (a.contains(null)) a.remove(null); a;});
      dumpArgs = dumpArgs.concat([for (i in params.defines) i.toString()]);
      dumpArgs = dumpArgs.concat([for (i in params.params) i.toString()]);
      while (dumpArgs.contains(''))
        dumpArgs.remove('');

      File.saveContent('dump.hxml', dumpArgs.join('\n\n'));
    }

    if (params.compile)
    {
      var code = Sys.command('haxe', buildArgs);

      if (code == 0) info('Done!');
      else
      {
        error('There was an error with compiling!');
        return;
      }
    }

    if (params.launch)
    {
      info('Launching game...');
      if (params.debug) Sys.command('hl', ['export/windows/debug/bin/Main.hl']);
      else
        Sys.command('export\\windows\\release\\bin\\Funkin.exe');
    }
  }

  static function setupLibraries():Void
  {
    // the fucking game engine that makes the fucking game work
    addHaxeLibrary('heaps');

    // the fucking backend that makes the fucking game engine work
    addHaxeLibrary('hlsdl');

    // the fucking backend that makes the fucking audio work
    addHaxeLibrary('hlminiaudio');

    // idfk if i'll fully implement this but it would be required for visualizers and waveforms so
    // addHaxeLibrary('grig.audio');

    // the fucking haxelib that makes the fucking randomization work
    addHaxeLibrary('random');

    // the fucking backend that makes the fucking ui work
    addHaxeLibrary('domkit');
  }

  static function setupDefines():Void
  {
    if (params.debug) setHaxeDefine('debug');
    else
      setHaxeDefine('hlgen.makefile', true, 'hxcpp');
    setHaxeDefine('multidriver');
    setHaxeDefine('no-deprecation-warnings');
    setHaxeDefine('resourcesPath', true, 'assets');
    setHaxeDefine('REDIRECT_ASSETS');
    setHaxeDefine('windowSize', '1280x720');
    setHaxeDefine('windowTitle', 'Friday Night Funkin\': Heaps Engine');
  }

  static function addHaxeLibrary(library:String):Void
  {
    for (lib in params.libraries)
      if (lib.id == library) return;
    params.libraries.push({id: library});
  }

  static function addHaxeMacro(macroNCheese:String, dump:Bool = true):Void
  {
    params.macros.push({id: macroNCheese, dump: dump});
  }

  static function addHaxeParam(param:String):Void
  {
    params.params.push({id: param});
  }

  static function setHaxeDefine(def:String, active:Bool = true, ?value:String):Void
  {
    for (i in 0...params.defines.length)
      if (params.defines[i].id == def)
      {
        params.defines[i] = {active: active, id: def, value: value};
        return;
      }
    params.defines.push({active: active, id: def, value: value});
  }

  static function setHaxeMain(main:String):Void
  {
    if (params.main == null) params.main = {id: main};
  }

  static function setHLCompilePath(path:String):Void
  {
    if (params.compilePath == null) params.compilePath = {id: path};
  }

  static function addClassPath(path:String):Void
  {
    for (classPath in params.classPaths)
      if (classPath.id == path) return;
    params.classPaths.push({id: path});
  }

  static function setPlatform(platform:String):Void
  {
    params.platform = platform;
  }

  static function info(message:String):Void
  {
    Sys.println(' INFO '.info() + ' $message');
  }

  static function error(message:String):Void
  {
    Sys.println(' ERROR '.error() + ' $message');
  }
}

@:structInit
class CompileParams
{
  public var debug:Bool = true;
  public var launch:Bool = true;
  public var compile:Bool = true;
  public var dump:Bool = false;
  public var plugin:Bool = false;
  public var xml:Bool = false;
  public var platform:String = '';
  public var defines:Array<CompileDefine> = [];
  public var libraries:Array<HaxeLibrary> = [];
  public var macros:Array<HaxeMacro> = [];
  public var params:Array<HaxeParam> = [];
  public var main:Null<HaxeMain> = null;
  public var compilePath:Null<CompilePath> = null;
  public var classPaths:Array<ClassPath> = [];
}

@:structInit
class CompileDefine
{
  public var active:Bool;
  public var id:String;
  public var value:Null<String>;

  public function toArgs():Array<String>
  {
    return active ? ['-D', ('$id${value == null ? '' : '=$value'}')] : [];
  }

  public function toString():String
  {
    return active ? ('-D $id${value == null ? '' : '=$value'}') : '';
  }
}

@:structInit
class HaxeLibrary
{
  public var id:String;

  public function toArgs():Array<String>
  {
    return ['-lib', id];
  }

  public function toString():String
  {
    return '-lib $id';
  }
}

@:structInit
class HaxeMacro
{
  public var id:String;
  public var dump:Bool = true;

  public function toArgs():Array<String>
  {
    return dump ? ['--macro', id] : [];
  }

  public function toString():String
  {
    return dump ? '--macro $id' : '';
  }
}

@:structInit
class HaxeParam
{
  public var id:String;

  public function toArgs():Array<String>
  {
    return ['--$id'];
  }

  public function toString():String
  {
    return '--$id';
  }
}

@:structInit
class ClassPath
{
  public var id:String;

  public function toArgs():Array<String>
  {
    return ['-cp', id];
  }

  public function toString():String
  {
    return '-cp $id';
  }
}

@:structInit
class HaxeMain
{
  public var id:String;

  public function toArgs():Array<String>
  {
    return ['--main', id];
  }

  public function toString():String
  {
    return '--main $id';
  }
}

@:structInit
class CompilePath
{
  public var id:String;
  public var comp:String = 'hl';

  public function toArgs():Array<String>
  {
    return ['-$comp', id];
  }

  public function toString():String
  {
    return '-$comp $id';
  }
}
