package funkin.game.song;

import funkin.util.FileUtil;
import funkin.ui.loading.LoadingScene.AssetPath;
import funkin.data.SongData.SongNoteData;
import funkin.util.song.SongUtil;
import funkin.data.SongHandler;
import funkin.data.SongData.SongChartData;

class Song
{
  public final id:String;

  public final difficulties:Map<String, SongDifficulty> = [];

  public final directories:Array<String>;

  public var variation:Null<String> = null;

  public var variationOf:Null<String> = null;

  public var name:String;

  public var instPath:String;

  public var vocalPaths:Array<String> = [];

  public function new(id:String)
  {
    this.id = id;

    var data = SongHandler.songData[id];

    directories = data.dirs;

    variation = data.variation;
    variationOf = data.variationOf;

    SongUtil.buildSongData(this, data.data, data.format);
  }

  public function queryAssets():Array<AssetPath>
  {
    var result:Array<AssetPath> = [];

    result.push({path: getInstPath(), type: SOUND});
    for (i in getVocalPaths())
      result.push({path: i, type: SOUND});

    return result;
  }

  public function getInstPath():String
  {
    for (dir in directories)
    {
      var normal = FileUtil.normalizePath(instPath, dir);
      if (normal == null) continue;
      // I'm biased towards flac so it gets to go first
      var found = FileUtil.findFileByExtension(normal, ['flac', 'opus', 'ogg', 'aiff', 'wav', 'mp3']);
      if (found != null) return found;
    }

    return instPath;
  }

  public function getVocalPaths():Array<String>
  {
    var paths = [];

    for (v in vocalPaths)
    {
      var added = false;
      for (dir in directories)
      {
        var normal = FileUtil.normalizePath(v, dir);
        if (normal == null) continue;
        // I'm biased towards flac so it gets to go first
        var found = FileUtil.findFileByExtension(normal, ['flac', 'opus', 'ogg', 'aiff', 'wav', 'mp3']);
        if (found != null)
        {
          paths.push(found);
          added = true;
          break;
        }
      }

      if (!added) paths.push(v);
    }

    return paths;
  }

  public function toString():String
  {
    return 'Song<$id>';
  }
}

class SongDifficulty
{
  public var id:String;

  public var scrollSpeed:Float = 1;

  public var notes:Array<SongNoteData> = [];

  public function new(id:String)
  {
    this.id = id;
  }
}

enum abstract ChartFormat(String)
{
  var KINETIC;
  var VSLICE;
  var PSYCH;
  var PSYCH_LEGACY;
  var LEGACY;
}
