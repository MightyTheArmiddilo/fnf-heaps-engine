package funkin.game;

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
import funkin.util.vslice.VSliceChartConverter;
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
  public static function queryAssets():Array<AssetPath>
  {
    var results = [];

    results = results.concat(NoteStyleHandler.queryAssets('funkin'));

    results.push({path: 'game/songs/blissful-erect/Inst.ogg', type: SOUND});
    results.push({path: 'game/songs/blissful-erect/Voices-qt.ogg', type: SOUND});
    results.push({path: 'game/songs/blissful-erect/Voices-bf.ogg', type: SOUND});
    results.push({path: 'game/songs/blissful-erect/chart.json', type: TEXT});

    return results;
  }

  var songId:String = 'blissful-erect';

  var inst:Sound;
  var oppVocals:Sound;
  var playerVocals:Sound;

  var gamePaused:Bool = false;

  var playerStrumline:Strumline;
  var opponentStrumline:Strumline;

  var scoreTxt:Text;
  var missesTxt:Text;

  var activeNotesTxt:Text;
  var totalNotesTxt:Text;
  var activeHoldNotesTxt:Text;
  var totalHoldNotesTxt:Text;
  var debugInfo:Bool = false;

  var peaks:Object;

  override public function create()
  {
    super.create();

    var bg = new Sprite(this);
    bg.tile = Tile.fromh2d(h2d.Tile.fromColor(0xFF555555, width, height));

    peaks = new Object(this);
    peaks.y = 100;

    trace(' AUDIO '.bg_red() + ' Loading instrumental...');
    inst = Cache.sounds.get('game/songs/$songId/Inst.ogg');

    trace(' AUDIO '.bg_red() + ' Loading opponent vocals...');
    oppVocals = Cache.sounds.get('game/songs/$songId/Voices-qt.ogg');

    trace(' AUDIO '.bg_red() + ' Loading player vocals...');
    playerVocals = Cache.sounds.get('game/songs/$songId/Voices-bf.ogg');

    playerStrumline = new Strumline(this, 'funkin', playerVocals, 'pbot1', this);
    playerStrumline.x = (width / 2 + Constants.STRUMLINE_X_OFFSET);
    playerStrumline.y = Preferences.downscroll ? height - playerStrumline.getBounds().height - Constants.STRUMLINE_Y_OFFSET : Constants.STRUMLINE_Y_OFFSET;
    playerStrumline.isPlayerControlled = true;
    playerStrumline.showCombo = true;
    playerStrumline.comboPopups.x = width / 3 * 2;
    playerStrumline.comboPopups.y = height / 3;

    opponentStrumline = new Strumline(this, 'funkin', oppVocals, 'pbot1', this);
    opponentStrumline.x = (Constants.STRUMLINE_X_OFFSET);
    opponentStrumline.y = Preferences.downscroll ? height - opponentStrumline.getBounds().height - Constants.STRUMLINE_Y_OFFSET : Constants.STRUMLINE_Y_OFFSET;
    opponentStrumline.isPlayerControlled = false;
    opponentStrumline.showCombo = false;
    opponentStrumline.comboPopups.x = width / 3;
    opponentStrumline.comboPopups.y = height / 3;

    trace(' DATA '.bg_cyan() + ' Loading chart...');
    playerStrumline.loadFromChart(VSliceChartConverter.convertChart(Res.load('game/songs/$songId/chart.json').toText(), 0, 'nightmare'));
    opponentStrumline.loadFromChart(VSliceChartConverter.convertChart(Res.load('game/songs/$songId/chart.json').toText(), 1, 'nightmare'));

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
    inst.play(false, 1);
    oppVocals.play(false, 1);
    playerVocals.play(false, 1);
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
  }

  override function dispose()
  {
    super.dispose();

    inst.stop();
    oppVocals.stop();
    playerVocals.stop();

    inst.dispose();
    oppVocals.dispose();
    playerVocals.dispose();
  }
}
