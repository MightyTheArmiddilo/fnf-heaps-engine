package funkin.util.vslice;

import funkin.data.SongData.SongMetadata;
import funkin.data.SongData.SongDifficultyData;
import haxe.Json;
import funkin.data.SongData.SongChartData;

/**
 * A member class of the chart converter family that
 * converts V-Slice charts to our charts.
 */
class VSliceConverter
{
  public static function convertChart(data:Dynamic):SongChartData
  {
    var vChart = parseChart(data);

    var result:SongChartData =
      {
        difficulties: [],
        version: '1.0.0'
      };

    for (diff => notes in vChart.notes)
    {
      var diffData:SongDifficultyData =
        {
          notes: [],
          scrollSpeed: 1
        };
      result.difficulties[diff] = diffData;
      diffData.scrollSpeed = vChart.scrollSpeed[diff];
      for (note in notes)
      {
        var nSide = note.data < 4 ? 0 : 1;
        diffData.notes.push(
          {
            time: note.time,
            dir: note.data % 4,
            length: note.length,
            strum: nSide == 1 ? 'opponent' : 'player'
          });
      }
    }

    return result;
  }

  public static function parseChart(data:Dynamic):VSliceChartData
  {
    var c = new VSliceChartData([]);

    for (f in Reflect.fields(data.notes))
    {
      var arr:Array<Dynamic> = Reflect.field(data.notes, f);
      c.notes[f] = [
        for (n in arr)
        {
          var r = new VSliceNoteData(n.time ?? n.t);
          r.data = n.data ?? n.d;
          r.length = n.length ?? n.l;
          r;
        }
      ];
    }

    for (f in Reflect.fields(data.scrollSpeed))
    {
      var speed = Reflect.field(data.scrollSpeed, f);
      c.scrollSpeed[f] = speed;
    }

    return c;
  }

  public static function convertMetadata(data:Dynamic, ?variation:String):SongMetadata
  {
    var vMeta = parseMetadata(data);

    var result:SongMetadata =
      {
        name: '',
        inst: '',
        vocals: [],
        version: '1.0.0'
      };

    result.name = vMeta.songName;
    var instSuffix = vMeta.playData?.characters?.instrumental?.length > 0 ? '-${vMeta.playData?.characters.instrumental}' : '';
    result.inst = 'Inst' + instSuffix;
    result.vocals = [];
    // for some reason variation isn't included in the vocal suffixes but I think using the inst suffix does the job of that

    for (v in vMeta.playData?.characters?.playerVocals ?? [])
      result.vocals.push('Voices' + (v != null ? '-$v' : '') + (variation != null ? '-$variation' : ''));

    for (v in vMeta.playData?.characters?.opponentVocals ?? [])
      result.vocals.push('Voices' + (v != null ? '-$v' : '') + (variation != null ? '-$variation' : ''));

    return result;
  }

  public static function parseMetadata(data:Dynamic):VSliceMetadata
  {
    var c = new VSliceMetadata();

    c.songName = data.songName ?? 'UNKNOWN';
    c.playData = new VSlicePlayData();
    c.playData.characters = new VSliceMetadataCharactersData();
    c.playData.characters.instrumental = data.playData?.characters?.instrumental ?? null;
    c.playData.characters.playerVocals = data.playData?.characters?.playerVocals ?? null;
    c.playData.characters.opponentVocals = data.playData?.characters?.opponentVocals ?? null;

    return c;
  }
}

class VSliceChartData
{
  public var notes:Map<String, Array<VSliceNoteData>>;

  public var scrollSpeed:Map<String, Float> = [];

  public function new(notes:Map<String, Array<VSliceNoteData>>)
  {
    this.notes = notes;
  }
}

class VSliceNoteData
{
  public var time:Float;

  public var data:Int;

  public var length:Float;

  public function new(time:Float)
  {
    this.time = time;
  }
}

class VSliceMetadata
{
  public var songName:String;

  public var playData:VSlicePlayData;

  public function new() {}
}

class VSlicePlayData
{
  public var characters:VSliceMetadataCharactersData;

  public function new() {}
}

class VSliceMetadataCharactersData
{
  public var instrumental:Null<String> = null;

  public var opponentVocals:Null<Array<String>> = null;

  public var playerVocals:Null<Array<String>> = null;

  public function new() {}
}
