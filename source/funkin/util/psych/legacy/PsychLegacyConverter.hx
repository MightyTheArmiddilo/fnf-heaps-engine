package funkin.util.psych.legacy;

import funkin.data.SongData.SongMetadata;
import funkin.data.SongData.SongDifficultyData;
import haxe.Json;
import funkin.data.SongData.SongChartData;

/**
 * A member class of the chart converter family that
 * converts Old Psych charts to our charts.
 */
class PsychLegacyConverter
{
  public static function convertChart(data:Dynamic):SongChartData
  {
    var pChart = parseChart(data);

    var result:SongChartData =
      {
        difficulties: [],
        version: '1.0.0'
      };

    for (diff => data in pChart)
    {
      var d:SongDifficultyData =
        {
          scrollSpeed: 1,
          notes: []
        }
      result.difficulties[diff] = d;
      d.scrollSpeed = data.speed;
      for (s in data.notes)
      {
        for (note in s.sectionNotes)
        {
          var n:Array<Dynamic> = note;
          var nSide = n[1] < 4 ? (s.mustHitSection ? 'player' : 'opponent') : (!s.mustHitSection ? 'player' : 'opponent');
          d.notes.push(
            {
              time: n[0],
              dir: Std.int(n[1] % 4),
              length: n[2],
              strum: nSide
            });
        }
      }
    }

    return result;
  }

  public static function convertMetadata(data:Dynamic):SongMetadata
  {
    var pChart = parseChart(data);

    var result:SongMetadata =
      {
        name: '',
        inst: '',
        vocals: [],
        version: '1.0.0'
      };

    result.name = pChart['normal'].song ?? pChart[[for (i in pChart.keys()) i][0]].song;
    result.inst = 'Inst';
    result.vocals = ['Voices'];

    return result;
  }

  public static function parseChart(data:Dynamic):Map<String, PsychLegacySwagSong>
  {
    var c:Map<String, PsychLegacySwagSong> = [];
    var diffs:Map<String, Dynamic> = data;
    for (i => data in diffs)
    {
      var notes:Array<Dynamic> = data.song.notes;
      c.set(i,
        {
          song: data.song.song,
          notes: [
            for (n in notes)
              {
                sectionNotes: n.sectionNotes,
                sectionBeats: n.sectionBeats,
                typeOfSection: n.typeOfSection,
                mustHitSection: n.mustHitSection,
                gfSection: n.gfSection,
                bpm: n.bpm,
                changeBPM: n.changeBPM,
                altAnim: n.altAnim
              }
          ],
          events: data.song.events,
          bpm: data.song.bpm,
          needsVoices: data.song.needsVoices,
          speed: data.song.speed,
          player1: data.song.player1,
          player2: data.song.player2,
          gfVersion: data.song.gfVersion,
          stage: data.song.stage,
          arrowSkin: data.song.arrowSkin,
          splashSkin: data.song.splashSkin,
          validScore: data.song.validScore
        });
    }

    return c;
  }
}

typedef PsychLegacySwagSong =
{
  var song:String;
  var notes:Array<PsychLegacySwagSection>;
  var events:Array<Dynamic>;
  var bpm:Float;
  var needsVoices:Bool;
  var speed:Float;

  var player1:String;
  var player2:String;
  var gfVersion:String;
  var stage:String;

  var arrowSkin:String;
  var splashSkin:String;
  var validScore:Bool;
}

typedef PsychLegacySwagSection =
{
  var sectionNotes:Array<Dynamic>;
  var sectionBeats:Float;
  var typeOfSection:Int;
  var mustHitSection:Bool;
  var gfSection:Bool;
  var bpm:Float;
  var changeBPM:Bool;
  var altAnim:Bool;
}
