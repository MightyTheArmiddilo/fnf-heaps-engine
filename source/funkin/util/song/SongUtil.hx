package funkin.util.song;

import funkin.util.psych.legacy.PsychLegacyConverter;
import funkin.data.SongData.SongMetadata;
import funkin.data.SongData.SongChartData;
import funkin.util.vslice.VSliceConverter;
import funkin.game.song.Song;
import funkin.game.song.Song.ChartFormat;

class SongUtil
{
  public static function determineChartFormat(data:Dynamic):ChartFormat
  {
    // Psych uses an offset field so we check for that
    if (data.song?.offset != null) return PSYCH;

    // If it isn't Psych we'll check Old Psych with gfVersion
    if (data.song?.gfVersion != null) return PSYCH_LEGACY;

    // If it's not Psych OR Old Psych and the song field is not null then this is a legacy Funkin' chart
    if (data.song != null) return LEGACY;

    // V-Slice has a notes map and a scrollSpeed map instead of Kinetic's difficulties map
    if (data.notes != null) return VSLICE;

    return KINETIC;
  }

  public static function extractId(fileName:String, format:ChartFormat):String
  {
    switch (format)
    {
      case KINETIC | VSLICE:
        return fileName.substring(0, fileName.lastIndexOf('-chart'));
      case PSYCH | PSYCH_LEGACY | LEGACY:
        return fileName.substring(0, fileName.lastIndexOf('-') == -1 ? fileName.length : fileName.lastIndexOf('-'));
    }

    return fileName;
  }

  public static function extractVariation(fileName:String, format:ChartFormat):String
  {
    switch (format)
    {
      case KINETIC | VSLICE:
        return fileName.substring(fileName.lastIndexOf('-chart') + '-chart'.length + 1);
      case PSYCH | PSYCH_LEGACY | LEGACY:
    }

    return '';
  }

  public static function extractDifficulty(fileName:String, format:ChartFormat):String
  {
    switch (format)
    {
      case KINETIC | VSLICE:
      case PSYCH | PSYCH_LEGACY | LEGACY:
        return fileName.lastIndexOf('-') == -1 ? 'normal' : fileName.substring(fileName.lastIndexOf('-') + 1);
    }

    return 'normal';
  }

  public static function buildSongData(song:Song, data:Dynamic, format:ChartFormat):Song
  {
    var chartData:SongChartData = null;
    var metadata:SongMetadata = null;
    switch (format)
    {
      case KINETIC:
        chartData = data.chart;
        if (data.metadata != null) metadata = data.metadata;
      case VSLICE:
        chartData = VSliceConverter.convertChart(data.chart);
        if (data.metadata != null) metadata = VSliceConverter.convertMetadata(data.metadata, song.variation);
      case PSYCH_LEGACY:
        chartData = PsychLegacyConverter.convertChart(data.difficulties);
        metadata = PsychLegacyConverter.convertMetadata(data.difficulties);
      case PSYCH | LEGACY:
    }

    song.name = metadata?.name ?? 'UNKNOWN';
    song.instPath = metadata?.inst ?? 'Inst';
    song.vocalPaths = metadata?.vocals ?? ['Voices'];

    for (diff => data in chartData.difficulties)
    {
      song.difficulties[diff] = new SongDifficulty(diff);
      var d = song.difficulties[diff];
      d.scrollSpeed = data.scrollSpeed;
      d.notes = data.notes;
    }

    return song;
  }
}
