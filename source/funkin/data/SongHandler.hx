package funkin.data;

import funkin.ui.loading.LoadingScene.AssetPath;
import hxd.Res;
import funkin.util.song.SongUtil;
import haxe.Json;
import funkin.game.song.Song;
import hxd.res.Any as RAny;
import funkin.util.AssetUtil;

using Lambda;

class SongHandler
{
  public static var songs:Map<String, Song> = [];

  public static var songFiles:Map<String, SongFileData> = [];

  public static var songData:Map<String, SongFileData> = [];

  public static function initialize():Void
  {
    for (song in songs)
      song = null;
    songs.clear();

    var jsons = AssetUtil.getFilesInDir('game/songs', function(res:RAny) {
      return res.entry.extension == 'json';
    });

    for (json in jsons)
    {
      var fileName = json.entry.name.substring(0, json.entry.name.lastIndexOf('.json'));
      if (fileName.contains('-metadata')) continue;
      var fileData = Json.parse(json.toText());
      var format = SongUtil.determineChartFormat(fileData);
      var data:Dynamic = switch (format)
      {
        case KINETIC | VSLICE:
          {chart: fileData, metadata: null};
        case PSYCH | PSYCH_LEGACY | LEGACY:
          fileData;
      }
      songFiles.set(fileName,
        {
          fileName: fileName,
          dirs: [json.entry.directory],
          data: data,
          format: format
        });
    }

    // id => dirs
    var uniques:Map<String, Array<String>> = [];
    for (file in songFiles)
    {
      var id = SongUtil.extractId(file.fileName, file.format);
      var variation = SongUtil.extractVariation(file.fileName, file.format);
      var fullId = '$id${variation == '' ? '' : '-$variation'}';
      if (!uniques.exists(fullId)) uniques[fullId] = [];
      if (!uniques[fullId].contains(file.dirs[0])) uniques[fullId].push(file.dirs[0]);
    }

    for (i => dirs in uniques)
    {
      songData.set(i,
        {
          fileName: i,
          dirs: dirs,
          data: null,
          format: null
        });
    }

    for (file in songFiles)
    {
      var id = SongUtil.extractId(file.fileName, file.format);
      var variation = SongUtil.extractVariation(file.fileName, file.format);
      var fullId = '$id${variation == '' ? '' : '-$variation'}';
      var data = songData[fullId];
      if (variation?.length > 0)
      {
        data.variation ??= variation;
        data.variationOf ??= id;
      }

      switch (file.format)
      {
        case KINETIC | VSLICE:
          data.data ??= {};
          var metadataFile = '$id-metadata';
          if (variation?.length > 0) metadataFile += '-$variation';
          if (Res.loader.exists('${file.dirs[0]}/$metadataFile.json')) data.data.metadata ??= Json.parse(Res.load('${file.dirs[0]}/$metadataFile.json')
            .toText());
          data.data.chart ??= file.data.chart;
          data.format = file.format;
        case PSYCH | PSYCH_LEGACY | LEGACY:
          data.data ??= {};
          data.data.difficulties ??= new Map<String, Dynamic>();
          var diff = SongUtil.extractDifficulty(file.fileName, file.format);
          data.data.difficulties.set(diff, file.data);
          data.format = file.format;
      }
    }

    for (id => data in songData)
    {
      songs[id] = new Song(id);
      trace(' SONG '.bold().bg_cyan() + ' Registered ${songs[id]} to Song registry.');
    }

    trace(' SONG '.bold().bg_cyan() + ' Registered ${songs.count()} Songs (${songs.count(i -> i.variation != null)} variations).');
  }

  public static function queryAssets(id:String, variation:String = ''):Array<AssetPath>
  {
    if (!exists(id, variation)) return [];
    return get(id, variation).queryAssets();
  }

  public static function get(id:String, variation:String = ''):Song
  {
    return songs[id + (variation == '' ? '' : '-$variation')];
  }

  public static function exists(id:String, variation:String = ''):Bool
  {
    return get(id, variation) != null;
  }
}

typedef SongFileData =
{
  var fileName:String;
  var ?dirs:Array<String>;
  var data:Dynamic;
  var format:ChartFormat;
  var ?variation:Null<String>;
  var ?variationOf:Null<String>;
}
