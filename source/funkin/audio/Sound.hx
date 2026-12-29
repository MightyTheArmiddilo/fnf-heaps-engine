package funkin.audio;

import miniaudio.Miniaudio.Sound as MASound;
import miniaudio.Miniaudio.StreamDecoder;
import miniaudio.types.PanMode;
import hxd.res.Resource;

// FIXME: All sounds seem to stop randomly for a moment while playing?

/**
 * A wrapper class for Miniaudio sound.
 */
class Sound
{
  public var time(get, set):Float;

  function get_time():Float
  {
    return ma_sound.time;
  }

  function set_time(value:Float):Float
  {
    return ma_sound.time = value;
  }

  public var timeSeconds(get, set):Float;

  function get_timeSeconds():Float
  {
    return ma_sound.timeSeconds;
  }

  function set_timeSeconds(value:Float):Float
  {
    return ma_sound.timeSeconds = value;
  }

  public var volume(get, set):Float;

  function get_volume():Float
  {
    return ma_sound.volume;
  }

  function set_volume(value:Float):Float
  {
    return ma_sound.volume = value;
  }

  public var pan(get, set):Float;

  function get_pan():Float
  {
    return ma_sound.pan;
  }

  function set_pan(value:Float):Float
  {
    return ma_sound.pan = value;
  }

  public var panMode(get, set):PanMode;

  function get_panMode():PanMode
  {
    return ma_sound.panMode;
  }

  function set_panMode(value:PanMode):PanMode
  {
    return ma_sound.panMode = value;
  }

  public var pitch(get, set):Float;

  function get_pitch():Float
  {
    return ma_sound.pitch;
  }

  function set_pitch(value:Float):Float
  {
    return ma_sound.pitch = value;
  }

  public var duration(get, never):Float;

  function get_duration():Float
  {
    return ma_sound.duration;
  }

  public var durationSeconds(get, never):Float;

  function get_durationSeconds():Float
  {
    return ma_sound.durationSeconds;
  }

  public var playing(get, never):Bool;

  function get_playing():Bool
  {
    return ma_sound.isPlaying();
  }

  public var lengthSamples(get, never):Int;

  function get_lengthSamples():Int
  {
    return ma_sound.lengthSamples;
  }

  public var loop:Bool;

  public var filePath:String;

  private var ma_sound:MASound;
  private var ma_decoder:StreamDecoder;

  public function new(filePath:String)
  {
    this.filePath = filePath;
    ma_sound = MASound.fromStream(ma_decoder = StreamDecoder.fromFile('assets/$filePath'));
    ma_sound.setOnComplete(() -> {
      if (loop) start(true);
    });

    Cache.sounds.all.push(this);
  }

  public function play(loop = false, volume = 1.0):Bool
  {
    if (ma_sound == null) return false;
    this.loop = loop;
    return ma_sound.startAtMilliseconds(time);
  }

  public function start(loop = false):Bool
  {
    if (ma_sound == null) return false;
    this.loop = loop;
    return ma_sound.start();
  }

  public function stop():Bool
  {
    if (ma_sound == null) return false;
    return ma_sound.stop();
  }

  public function pause():Bool
  {
    if (ma_sound == null) return false;
    var t = time;
    var res = ma_sound.stop();
    time = t;
    return res;
  }

  public function dispose():Void
  {
    if (ma_sound != null)
    {
      ma_sound.setOnComplete(null);
      ma_sound.dispose();
      ma_sound = null;
    }
    if (ma_decoder != null)
    {
      ma_decoder.dispose();
      ma_decoder = null;
    }
  }
}
