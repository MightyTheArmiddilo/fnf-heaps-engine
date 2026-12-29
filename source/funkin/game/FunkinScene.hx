package funkin.game;

import funkin.ui.loading.LoadingScene;
import funkin.data.SongHandler;
import funkin.game.song.Song;
import funkin.data.NoteStyleHandler;
import funkin.ui.loading.LoadingScene.AssetPath;
import funkin.graphics.Yuri;
import funkin.game.notes.HoldNote;
import funkin.util.NumberUtil;
import h2d.Object;
import h2d.Text;
import funkin.graphics.Tile;
import funkin.graphics.Sprite;
import funkin.game.notes.StrumlineNote;
import hxd.Event;
import funkin.util.vslice.VSliceConverter;
import funkin.game.notes.Strumline;
import hxd.Key;
import funkin.audio.Sound;
import funkin.ui.MusicBeatScene;
import hxd.Res;
import funkin.input.Controls;
import h2d.RenderContext;

/**
 * The Scene holding the main gameplay of Friday Night Funkin'.
 */
// TODO: There seems to be a lagspike sometimes when the player starts playing notes after a moment of not hitting any.

@:access(hxd.res.Sound)
class FunkinScene extends MusicBeatScene
{
  public static function queryAssets(params:FunkinParams):Array<AssetPath>
  {
    var results = [];

    results = results.concat(NoteStyleHandler.queryAssets('funkin'));

    results = results.concat(SongHandler.queryAssets(params.song, params.variation));

    return results;
  }

  public var params:FunkinParams;

  public var song:Null<Song>;

  public var songId(get, never):String;

  function get_songId():String
    return song?.id ?? '';

  public var difficulty:String;

  public var variation(get, never):String;

  function get_variation():String
  {
    return song?.variation ?? '';
  }

  public var inst:Sound;
  public var oppVocals:Sound;
  public var playerVocals:Sound;

  public var gamePaused:Bool = false;

  public var playerStrumline:Strumline;
  public var opponentStrumline:Strumline;

  public var scoreTxt:Text;
  public var missesTxt:Text;

  public var activeNotesTxt:Text;
  public var totalNotesTxt:Text;
  public var activeHoldNotesTxt:Text;
  public var totalHoldNotesTxt:Text;
  public var debugInfo:Bool = false;

  public function new(params:FunkinParams)
  {
    super();
    this.params = params;

    constructor = () -> new LoadingScene(queryAssets.bind(params), () -> new FunkinScene(params));
  }

  override public function create()
  {
    super.create();

    song = SongHandler.get(params.song, params.variation);
    difficulty = params.difficulty;

    trace('Loading song ${song.name} (${song.id}) $difficulty.');

    var bg = new Sprite(this);
    bg.tile = Tile.fromColor(0xFF555555, width, height);

    trace(' AUDIO '.bg_red() + ' Loading instrumental...');
    var instPath = song.getInstPath();
    inst = Cache.sounds.get(instPath);

    trace(' AUDIO '.bg_red() + ' Loading opponent vocals...');
    var oppPath = song.getVocalPaths()[1] ?? song.getVocalPaths()[0];
    oppVocals = Cache.sounds.get(oppPath);

    trace(' AUDIO '.bg_red() + ' Loading player vocals...');
    var playPath = song.getVocalPaths()[0];
    playerVocals = Cache.sounds.get(playPath);

    playerStrumline = new Strumline(this, 'player', 'funkin', playerVocals, 'pbot1', this);
    playerStrumline.x = (width / 2 + Constants.STRUMLINE_X_OFFSET);
    playerStrumline.y = Preferences.downscroll ? height - playerStrumline.getBounds().height - Constants.STRUMLINE_Y_OFFSET : Constants.STRUMLINE_Y_OFFSET;
    playerStrumline.isPlayerControlled = true;
    playerStrumline.showCombo = true;
    playerStrumline.comboPopups.x = width / 3 * 2;
    playerStrumline.comboPopups.y = height / 3;

    opponentStrumline = new Strumline(this, 'opponent', 'funkin', oppVocals, 'pbot1', this);
    opponentStrumline.x = (Constants.STRUMLINE_X_OFFSET);
    opponentStrumline.y = Preferences.downscroll ? height - opponentStrumline.getBounds().height - Constants.STRUMLINE_Y_OFFSET : Constants.STRUMLINE_Y_OFFSET;
    opponentStrumline.isPlayerControlled = false;
    opponentStrumline.showCombo = false;
    opponentStrumline.comboPopups.x = width / 3;
    opponentStrumline.comboPopups.y = height / 3;

    trace(' DATA '.bg_cyan() + ' Loading chart...');
    playerStrumline.loadFromChart(song.difficulties[difficulty]);
    opponentStrumline.loadFromChart(song.difficulties[difficulty]);

    scoreTxt = new Text(hxd.res.DefaultFont.get(), this);
    scoreTxt.scale(2);
    scoreTxt.textAlign = Center;
    scoreTxt.x = width / 2 + 100;

    missesTxt = new Text(hxd.res.DefaultFont.get(), this);
    missesTxt.scale(2);
    missesTxt.textAlign = Center;
    missesTxt.x = width / 2 - 100;

    if (debugInfo)
    {
      activeNotesTxt = new Text(hxd.res.DefaultFont.get(), this);
      activeNotesTxt.scale(2);
      activeNotesTxt.textAlign = Center;
      activeNotesTxt.x = width / 2;
      activeNotesTxt.y = 100;

      totalNotesTxt = new Text(hxd.res.DefaultFont.get(), this);
      totalNotesTxt.scale(2);
      totalNotesTxt.textAlign = Center;
      totalNotesTxt.x = width / 2;
      totalNotesTxt.y = 175;

      activeHoldNotesTxt = new Text(hxd.res.DefaultFont.get(), this);
      activeHoldNotesTxt.scale(2);
      activeHoldNotesTxt.textAlign = Center;
      activeHoldNotesTxt.x = width / 2;
      activeHoldNotesTxt.y = 250;

      totalHoldNotesTxt = new Text(hxd.res.DefaultFont.get(), this);
      totalHoldNotesTxt.scale(2);
      totalHoldNotesTxt.textAlign = Center;
      totalHoldNotesTxt.x = width / 2;
      totalHoldNotesTxt.y = 325;
    }

    startSong();
  }

  public function startSong():Void
  {
    if (inst != null) inst.play(false, 1);
    if (oppVocals != null) oppVocals.play(false, 1);
    if (playerVocals != null) playerVocals.play(false, 1);
  }

  override function sync(ctx:RenderContext)
  {
    super.sync(ctx);

    scoreTxt.text = 'Score: ' + NumberUtil.formatNumber(Std.int(playerStrumline.score));
    missesTxt.text = 'Misses: ' + NumberUtil.formatNumber(Std.int(playerStrumline.misses));

    if (debugInfo)
    {
      activeNotesTxt.text = 'Active Notes\n'
        + NumberUtil.formatNumber(opponentStrumline.activeNotes)
        + ' | '
        + NumberUtil.formatNumber(playerStrumline.activeNotes + opponentStrumline.activeNotes)
        + ' | '
        + NumberUtil.formatNumber(playerStrumline.activeNotes);

      totalNotesTxt.text = 'Total Notes\n'
        + NumberUtil.formatNumber(opponentStrumline.totalNotes)
        + ' | '
        + NumberUtil.formatNumber(playerStrumline.totalNotes + opponentStrumline.totalNotes)
        + ' | '
        + NumberUtil.formatNumber(playerStrumline.totalNotes);

      activeHoldNotesTxt.text = 'Active Hold Notes\n'
        + NumberUtil.formatNumber(opponentStrumline.activeHoldNotes)
        + ' | '
        + NumberUtil.formatNumber(playerStrumline.activeHoldNotes + opponentStrumline.activeHoldNotes)
        + ' | '
        + NumberUtil.formatNumber(playerStrumline.activeHoldNotes);

      totalHoldNotesTxt.text = 'Total Hold Notes\n'
        + NumberUtil.formatNumber(opponentStrumline.totalHoldNotes)
        + ' | '
        + NumberUtil.formatNumber(playerStrumline.totalHoldNotes + opponentStrumline.totalHoldNotes)
        + ' | '
        + NumberUtil.formatNumber(playerStrumline.totalHoldNotes);
    }

    if (Key.isPressed(Key.ENTER))
    {
      if (!gamePaused)
      {
        if (inst != null) inst.pause();
        if (oppVocals != null) oppVocals.pause();
        if (playerVocals != null) playerVocals.pause();

        gamePaused = true;
      }
      else
      {
        if (inst != null) inst.play();
        if (oppVocals != null) oppVocals.play();
        if (playerVocals != null) playerVocals.play();

        gamePaused = false;
      }
    }

    if (Key.isPressed(Key.P))
    {
      playerStrumline.noteStyleId = playerStrumline.noteStyleId == 'funkin' ? 'pixel' : 'funkin';
    }

    if (inst != null && playerStrumline.connectedSound == null) playerStrumline.time = inst.time;
    if (inst != null && opponentStrumline.connectedSound == null) opponentStrumline.time = inst.time;
  }

  override function dispose()
  {
    super.dispose();

    if (inst != null) inst.stop();
    if (oppVocals != null) oppVocals.stop();
    if (playerVocals != null) playerVocals.stop();

    if (inst != null) inst.dispose();
    if (oppVocals != null) oppVocals.dispose();
    if (playerVocals != null) playerVocals.dispose();
  }
}

typedef FunkinParams =
{
  var song:String;
  var ?variation:String;
  var difficulty:String;
}
