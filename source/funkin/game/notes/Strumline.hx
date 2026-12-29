package funkin.game.notes;

import funkin.data.SongData.SongDifficultyData;
import funkin.graphics.Tile;
import funkin.graphics.Sprite;
import funkin.game.scoring.ComboPopups;
import funkin.game.scoring.Scoring;
import funkin.input.InputQueue;
import funkin.data.SongData.SongChartData;
import funkin.audio.Sound;
import funkin.data.SongData.SongNoteData;
import funkin.game.notes.notestyles.NoteStyle;
import funkin.data.NoteStyleHandler;
import funkin.input.Controls;
import hxd.Res;
import h2d.Bitmap;
import h2d.Object;
import funkin.graphics.InputObject;
import funkin.graphics.PoolObject;
import h2d.RenderContext;

/**
 * A group of objects all in relation to notes.
 */
@:access(hxd.res.Sound)
class Strumline extends InputObject
{
  public var strumlineNotes:Object;
  public var notes:PoolObject;
  public var holdNotes:PoolObject;
  public var noteSplashes:PoolObject;
  public var holdCovers:PoolObject;

  public var maxSplashes:Int = 6;

  public var isPlayerControlled(default, set):Bool = false;

  function set_isPlayerControlled(value:Bool):Bool
  {
    isPlayerControlled = value;
    for (note in strumlineNotes)
      cast(note, StrumlineNote).isPlayer = value;
    return value;
  }

  public var pressQueue:InputQueue;
  public var releaseQueue:InputQueue;

  public var scrollSpeed:Float = 3.0;
  public var songNoteData:Array<SongNoteData> = [];

  public var scoringSystem:String;
  public var misses:Int = 0;
  public var score:Float = 0;
  public var combo:Int = 0;
  public var comboPopups:ComboPopups;
  public var showCombo:Bool = false;

  var nextNoteIndex:Int = -1;

  public var connectedSound:Null<Sound>;

  @:isVar public var time(get, set):Float;

  function get_time():Float
  {
    if (connectedSound != null) return (connectedSound?.time ?? 0);
    else
      return time;
  }

  function set_time(value:Float):Float
  {
    if (connectedSound != null) return (connectedSound != null) ? connectedSound.time = value : 0;
    else
      return time = value;
  }

  public var strumlineSize:Float = 104;
  public var noteSpacing:Float = 112;
  public var initialOffset:Float = -78.3;

  public var activeNotes:Int = 0;
  public var totalNotes:Int = 0;

  public var activeHoldNotes:Int = 0;
  public var totalHoldNotes:Int = 0;

  public var renderDistance:Float = 720;
  public var renderDistanceMs(get, never):Float;

  function get_renderDistanceMs():Float
  {
    return renderDistance / Constants.PIXELS_PER_MS / (scrollSpeed < 1 ? scrollSpeed : 1);
  }

  public var canSplash(get, default):Bool = true;

  function get_canSplash():Bool
  {
    return canSplash && noteStyle.data.assets.noteSplashes.data.enabled;
  }

  public var noteStyleId(default, set):String = 'funkin';

  function set_noteStyleId(value:String):String
  {
    noteStyleId = value;
    refreshNoteStyle();
    if (!noteStyle.cachedAssets) noteStyle.cacheAssets();
    return noteStyleId;
  }

  public var noteStyle(get, never):NoteStyle;

  function get_noteStyle():NoteStyle
  {
    return NoteStyleHandler.noteStyles[noteStyleId];
  }

  public var id:Null<String>;

  public function new(?parent:Object, ?id:String, noteStyleId:String = 'funkin', ?sound:Sound, scoreSystem:String = 'pbot1', ?comboPopupParent:Object)
  {
    if (comboPopupParent != null) comboPopups = new ComboPopups(comboPopupParent, noteStyleId);

    super(parent);

    if (comboPopupParent == null) comboPopups = new ComboPopups(this, noteStyleId);

    this.id = id;

    connectedSound = sound;

    this.noteStyleId = noteStyleId;

    strumlineNotes = new Object(this);

    holdNotes = new PoolObject(this);

    holdCovers = new PoolObject(this);

    notes = new PoolObject(this);

    noteSplashes = new PoolObject(this);

    for (i in 0...4)
    {
      var strumNote = new StrumlineNote(strumlineNotes, noteStyleId, i);
      strumNote.playAnim('idle');
      strumNote.resetCenter();
      strumNote.x += i * noteSpacing;
      strumNote.isPlayer = isPlayerControlled;
    }

    pressQueue = new InputQueue();
    releaseQueue = new InputQueue();

    scoringSystem = scoreSystem;
  }

  public function refreshNoteStyle():Void
  {
    if (strumlineNotes != null)
    {
      for (note in strumlineNotes)
      {
        cast(note, StrumlineNote).noteStyleId = noteStyleId;
        cast(note, StrumlineNote).playAnim('idle');
        cast(note, StrumlineNote).resetCenter();
      }
    }

    if (notes != null)
    {
      for (note in notes)
      {
        cast(note, Note).noteStyleId = noteStyleId;
        cast(note, Note).playAnim('idle');
      }
    }

    if (holdNotes != null)
    {
      for (hold in holdNotes)
      {
        cast(hold, HoldNote).noteStyleId = noteStyleId;
      }
    }

    if (holdCovers != null)
    {
      for (cover in holdCovers)
      {
        cast(cover, HoldCover).noteStyleId = noteStyleId;
      }
    }

    if (comboPopups != null) comboPopups.noteStyleId = noteStyleId;
  }

  public function updateNotes():Void
  {
    if (notes == null) return;

    for (note in notes)
    {
      var castNote:Note = cast note;
      if (!castNote.active || !castNote.visible) continue;
      note.y = (Preferences.downscroll ? 1 : -1) * (time - castNote.time) * scrollSpeed * Constants.PIXELS_PER_MS;

      if (!isPlayerControlled && !castNote.missed && !castNote.wasHit)
      {
        if (time - castNote.time >= 0)
        {
          // if there's still a hold note that depends on this note,
          // keep it active so it doesn't respawn with new data
          if (castNote.holdNote != null) castNote.visible = false;
          else
            castNote.active = false;
          castNote.wasHit = true;
          activeNotes -= 1;
          playConfirm(castNote.direction);
          if (connectedSound != null) connectedSound.volume = 1;
          combo += 1;
          if (showCombo) comboPopups.play(Scoring.judgeNote(0, scoringSystem), combo);
        }
      }

      if (!castNote.wasHit && !castNote.missed && time - castNote.time > Scoring.getHitWindow(scoringSystem))
      {
        // if there's still a hold note that depends on this note,
        // keep it active so it doesn't respawn with new data
        if (castNote.holdNote != null) castNote.visible = false;
        else
          castNote.active = false;
        castNote.missed = true;
        activeNotes -= 1;
        misses += 1;
        if (connectedSound != null) connectedSound.volume = 0;
        combo = 0;
      }
    }

    if (holdNotes == null) return;

    for (hold in holdNotes)
    {
      var castHold:HoldNote = cast hold;
      if (!castHold.active) continue;
      castHold.speed = scrollSpeed;
      hold.y = (Preferences.downscroll ? 1 : -1) * (time - castHold.time - (castHold.fullLength - castHold.length)) * castHold.speed * Constants.PIXELS_PER_MS
        + strumlineSize / 2;

      if (!isPlayerControlled)
      {
        if (time - castHold.time >= 0)
        {
          if (!castHold.missed && castHold.note.wasHit && !castHold.note.missed)
          {
            if (castHold.cover == null) playHoldCover(castHold.direction, castHold);
            else if (castHold.cover.curAnim.name == 'start') castHold.cover.playAnim('hold');
            castHold.length = Math.max(0, Math.min(castHold.fullLength, (castHold.time + castHold.fullLength) - time));
            hold.y = strumlineSize / 2;
            if (connectedSound != null) connectedSound.volume = 1;
            playConfirm(castHold.direction);

            if (castHold.length <= 10)
            {
              castHold.cover.active = false;
              castHold.active = false;
              castHold.note.active = false;
              activeHoldNotes -= 1;
            }
          }
          else if (!castHold.missed && castHold.note.wasHit)
          {
            if (castHold.cover != null) castHold.cover.active = false;
            castHold.missed = true;
            if (castHold.length < castHold.fullLength) castHold.length = Math.max(0,
              Math.min(castHold.fullLength, (castHold.time + castHold.fullLength) - time));
          }
          else if (!castHold.missed && castHold.note.missed)
          {
            if (castHold.cover != null) castHold.cover.active = false;
            castHold.missed = true;
          }
          else if (time - castHold.time - castHold.fullLength > Scoring.getHitWindow(scoringSystem))
          {
            if (castHold.cover != null) castHold.cover.active = false;
            castHold.active = false;
            castHold.note.active = false;
            activeHoldNotes -= 1;
          }
        }
      }
      else
      {
        if (time - castHold.time >= 0)
        {
          if (Controls.getNote(castHold.direction).down && !castHold.missed && castHold.note.wasHit && !castHold.note.missed)
          {
            if (castHold.cover == null) playHoldCover(castHold.direction, castHold);
            else if (castHold.cover.curAnim.name == 'start') castHold.cover.playAnim('hold');
            castHold.length = Math.max(0, Math.min(castHold.fullLength, (castHold.time + castHold.fullLength) - time));
            hold.y = strumlineSize / 2;
            if (connectedSound != null) connectedSound.volume = 1;
            playConfirm(castHold.direction);
            score += Scoring.getHoldScoreBonusPerSecond(scoringSystem) * dt;

            if (castHold.length <= 10)
            {
              castHold.cover.playAnim('end');
              castHold.active = false;
              castHold.note.active = false;
              activeHoldNotes -= 1;
            }
          }
          else if (!castHold.missed && castHold.note.wasHit)
          {
            if (castHold.cover != null) castHold.cover.active = false;
            if (castHold.length > Scoring.getHoldDropGraceWindow(scoringSystem))
            {
              castHold.missed = true;
              score += Scoring.getHoldDropPenaltyPerSecond(scoringSystem) * castHold.length / 1000;
            }
            if (castHold.length < castHold.fullLength) castHold.length = Math.max(0,
              Math.min(castHold.fullLength, (castHold.time + castHold.fullLength) - time));
          }
          else if (!castHold.missed && castHold.note.missed)
          {
            if (castHold.cover != null) castHold.cover.active = false;
            castHold.missed = true;
          }
          else if (castHold.missed && time - castHold.time - castHold.fullLength > Scoring.getHitWindow(scoringSystem))
          {
            if (castHold.cover != null) castHold.cover.active = false;
            castHold.active = false;
            castHold.note.active = false;
            activeHoldNotes -= 1;
          }
        }
      }
    }
  }

  public function loadFromChart(chart:SongDifficultyData):Void
  {
    songNoteData = [];

    for (n in chart.notes)
      if (n.strum == id) songNoteData.push(n);

    nextNoteIndex = -1;

    sortNotes();

    warmPools();

    scrollSpeed = chart.scrollSpeed;
  }

  public function warmPools():Void
  {
    var rd = renderDistanceMs;
    var window = Scoring.getHitWindow(scoringSystem);

    var liveNotes:Array<Int> = [];
    var peakNotes:Array<Int> = [];

    var startingNote:Int = 0;
    for (i in 0...songNoteData.length)
    {
      while (songNoteData[startingNote].time < songNoteData[i].time - window)
      {
        liveNotes.remove(startingNote);
        startingNote++;
      }

      if (!liveNotes.contains(i)) liveNotes.push(i);

      var j = startingNote + 1;
      while (songNoteData[j] != null
        && songNoteData[j].time >= songNoteData[i].time - window
        && songNoteData[j].time <= songNoteData[i].time + rd)
      {
        if (!liveNotes.contains(j)) liveNotes.push(j);
        j++;
      }

      if (liveNotes.length > peakNotes.length) peakNotes = liveNotes.copy();
    }

    for (i in peakNotes)
    {
      noteFromData(songNoteData[i]);
    }

    for (i in notes)
    {
      var n:Note = cast i;
      n.active = false;
      activeNotes -= 1;
      if (n.holdNote != null)
      {
        n.holdNote.active = false;
        activeHoldNotes -= 1;
      }
    }

    for (i in 0...maxSplashes)
    {
      playNoteSplash(0).active = false;
    }

    for (i in 0...4)
    {
      playHoldCover(0).active = false;
    }

    for (i in 0...comboPopups.maxPopups)
    {
      comboPopups.playJudgement('sick').active = false;
      for (i in comboPopups.playCombo(0))
        i.active = false;
    }
  }

  public function sortNotes(?notes:Array<SongNoteData>):Array<SongNoteData>
  {
    (notes ?? songNoteData).sort((a, b) -> {
      return a.time > b.time ? 1 : -1;
    });
    return notes ?? songNoteData;
  }

  public function sortNoteObjects(?notes:Array<Object>):Array<Object>
  {
    (notes ?? this.notes.children).sort((a, b) -> {
      var castA:Note = cast a;
      var castB:Note = cast b;
      return castA.time > castB.time ? 1 : -1;
    });
    return notes ?? this.notes.children;
  }

  public function getNotesMayHit():Array<Object>
  {
    var mayHit:Array<Object> = [];

    for (note in notes)
    {
      if (note == null) continue;
      var castNote = cast note;
      if (castNote.active && castNote.visible && Math.abs(time - castNote.time) <= Scoring.getHitWindow(scoringSystem)) mayHit.push(note);
    }

    return mayHit;
  }

  public function getNotesFromDir(dir:Int, ?notes:Array<Object>):Array<Object>
  {
    var direction:Array<Object> = [];
    if (notes == null) notes = this.notes.children;
    for (note in notes)
    {
      var castNote:Note = cast note;

      if (castNote.direction == dir && castNote.active) direction.push(note);
    }

    return direction;
  }

  public function noteFromData(noteData:SongNoteData):Note
  {
    var note:Note;
    var al = notes.findInactive();
    if (al != null)
    {
      note = cast al;
      note.reset(noteStyleId, noteData);
    }
    else
    {
      note = new Note(notes, noteStyleId, noteData);
      totalNotes += 1;
    }

    activeNotes += 1;
    note.y = (Preferences.downscroll ? 1 : -1) * note.time * scrollSpeed * Constants.PIXELS_PER_MS;
    note.x = note.direction * noteSpacing;

    if (note.fullLength > 0)
    {
      var hold:HoldNote;
      var al = holdNotes.findInactive();
      if (al != null)
      {
        hold = cast al;
        hold.reset(noteStyleId, noteData);
      }
      else
      {
        hold = new HoldNote(holdNotes, noteStyleId, noteData);
        totalHoldNotes += 1;
      }

      hold.cover = null;
      activeHoldNotes += 1;
      hold.y = (Preferences.downscroll ? 1 : -1) * (time - hold.time) * scrollSpeed * Constants.PIXELS_PER_MS + strumlineSize / 2;
      @:privateAccess hold.x = note.x + (note.tile.width * note.scaleX) / 2 - hold.graphicWidth / 2;
      note.holdNote = hold;
      hold.note = note;
    }
    else
      note.holdNote = null;

    return note;
  }

  public function playConfirm(dir:Int)
  {
    cast(strumlineNotes.children[dir], StrumlineNote).playConfirm();
  }

  public function playPress(dir:Int)
  {
    cast(strumlineNotes.children[dir], StrumlineNote).playPress();
  }

  public function playStatic(dir:Int)
  {
    cast(strumlineNotes.children[dir], StrumlineNote).playStatic();
  }

  public function generateNewNotes():Void
  {
    var hitWindowStart = time - Scoring.getHitWindow(scoringSystem);
    var renderWindowStart = time + renderDistanceMs;

    for (noteIndex in nextNoteIndex...songNoteData.length)
    {
      var note:Null<SongNoteData> = songNoteData[noteIndex];
      if (note == null) continue;
      if (note.time < hitWindowStart)
      {
        nextNoteIndex = noteIndex + 1;
        continue;
      }
      if (note.time > renderWindowStart) break;

      var noteSprite:Note = noteFromData(note);
      noteSprite.active = true;
      noteSprite.visible = true;

      if (noteSprite.holdNote != null) noteSprite.holdNote.active = true;

      nextNoteIndex = noteIndex + 1;
    }
  }

  override public function sync(ctx:RenderContext)
  {
    super.sync(ctx);

    processInputs();

    generateNewNotes();

    updateNotes();
  }

  override public function keyPush(event:ControlEvent)
  {
    if (!isPlayerControlled) return;

    pressQueue.addEvent(event.keyCode, time);
  }

  override public function keyUp(event:ControlEvent)
  {
    if (!isPlayerControlled) return;

    releaseQueue.addEvent(event.keyCode, time);
  }

  public function processInputs():Void
  {
    if (!isPlayerControlled) return;

    for (e in pressQueue)
    {
      if (Controls.anyRecognizes(['noteLeft', 'noteDown', 'noteUp', 'noteRight'], e.key))
      {
        var noteDir = 0;

        if (Controls.get('noteLeft').recognizesKey(e.key)) noteDir = 0;
        if (Controls.get('noteDown').recognizesKey(e.key)) noteDir = 1;
        if (Controls.get('noteUp').recognizesKey(e.key)) noteDir = 2;
        if (Controls.get('noteRight').recognizesKey(e.key)) noteDir = 3;

        var note:Note = cast sortNoteObjects(getNotesFromDir(noteDir, getNotesMayHit()))[0];
        var timing = e.time - note?.time;
        var judgement = Scoring.judgeNote(timing, scoringSystem);

        if (judgement != 'miss')
        {
          if (note == null) continue;
          playConfirm(noteDir);
          // if there's still a hold note that depends on this note,
          // keep it active so it doesn't respawn with new data
          if (note.holdNote != null) note.visible = false;
          else
            note.active = false;
          note.wasHit = true;
          activeNotes -= 1;
          score += Scoring.scoreNote(timing, scoringSystem);
          combo += 1;
          if (showCombo) comboPopups.play(judgement, combo);
          if (Scoring.getSplashRatings(scoringSystem).contains(judgement)) playNoteSplash(noteDir);
          if (connectedSound != null) connectedSound.volume = 1;
        }
        else
        {
          playPress(noteDir);
          score += Scoring.getGhostPenalty(scoringSystem);
          if (connectedSound != null) connectedSound.volume = 0;
        }
      }
    }

    for (e in releaseQueue)
    {
      if (Controls.anyRecognizes(['noteLeft', 'noteDown', 'noteUp', 'noteRight'], e.key))
      {
        var noteDir = 0;

        if (Controls.get('noteLeft').recognizesKey(e.key)) noteDir = 0;
        if (Controls.get('noteDown').recognizesKey(e.key)) noteDir = 1;
        if (Controls.get('noteUp').recognizesKey(e.key)) noteDir = 2;
        if (Controls.get('noteRight').recognizesKey(e.key)) noteDir = 3;

        playStatic(noteDir);
      }
    }
  }

  public function playNoteSplash(dir:Int):NoteSplash
  {
    if (!canSplash) return null;
    var noteSplash:NoteSplash;
    var al = noteSplashes.findInactive();
    if (al != null)
    {
      noteSplash = cast al;
      noteSplash.reset(noteStyleId, dir);
    }
    else if (noteSplashes.children.length >= maxSplashes)
    {
      noteSplash = cast noteSplashes.children[0];
      noteSplash.reset(noteStyleId, dir);
    }
    else
    {
      noteSplash = new NoteSplash(noteSplashes, noteStyleId, dir);
    }

    noteSplash.active = true;
    noteSplash.x = noteSplash.direction * noteSpacing;
    return noteSplash;
  }

  public function playHoldCover(dir:Int, ?hold:HoldNote):HoldCover
  {
    if (!canSplash) return null;
    var cover:HoldCover;
    var al = holdCovers.findInactive();
    if (al != null)
    {
      cover = cast al;
      cover.reset(noteStyleId, dir);
    }
    else
    {
      cover = new HoldCover(holdCovers, noteStyleId, dir);
    }

    if (hold != null) hold.cover = cover;

    cover.active = true;

    cover.x = cover.direction * noteSpacing;
    cover.x += strumlineSize / 2;
    cover.x -= cover.tile.width / 2;
    cover.x += -12; // hardcoded adjustment, because funkin crew is evil.

    cover.y = strumlineSize / 2;
    cover.y += -86; // hardcoded adjustment, because funkin crew is evil.
    return cover;
  }
}
