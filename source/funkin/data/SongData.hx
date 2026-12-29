package funkin.data;

/**
 * The data for a song's chart.
 */
typedef SongChartData =
{
  var difficulties:Map<String, SongDifficultyData>;

  /**
   * The chart format version used with this chart
   */
  var version:String;
}

typedef SongDifficultyData =
{
  /**
   * How fast the notes move.
   */
  var ?scrollSpeed:Float;

  /**
   * An array of the notes in the chart.
   */
  var notes:Array<SongNoteData>;
}

/**
 * Data for a note in a song chart.
 */
typedef SongNoteData =
{
  /**
   * The time at which this note occurs.
   */
  var time:Float;

  /**
   * The direction this note is facing.
   */
  // TODO: Multi-key support might be fun(?)
  var dir:Int;

  /**
   * The length of this note.
   */
  var length:Float;

  /**
   * The id of the strumline this note is on.
   */
  var strum:String;
}

/**
 * Metadata for a song.
 */
typedef SongMetadata =
{
  /**
   * The display name for the song.
   */
  var name:String;

  /**
   * The path to the instrumental of this song.
   */
  var inst:String;

  /**
   * An array of paths to vocals used in this song.
   */
  var ?vocals:Array<String>;

  /**
   * The metadata format version used with this song.
   */
  var version:String;
}
