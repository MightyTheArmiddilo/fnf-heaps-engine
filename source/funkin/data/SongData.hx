package funkin.data;

/**
 * The data for a song's chart.
 */
typedef SongChartData =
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
}
