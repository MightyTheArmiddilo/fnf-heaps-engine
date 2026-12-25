package funkin.data;

import funkin.ui.loading.LoadingScene.AssetPath;
import hxd.res.Any as RAny;
import funkin.util.AssetUtil;
import haxe.Json;
import funkin.game.notes.notestyles.NoteStyle;

/**
 * A handler for note styles.
 */
class NoteStyleHandler
{
  public static final noteStyles:Map<String, NoteStyle> = [];

  public static function initialize():Void
  {
    for (noteStyle in noteStyles)
      noteStyle = null;
    noteStyles.clear();

    var jsons = AssetUtil.getFilesInDir('game/notestyles', function(res:RAny) {
      return res.entry.extension == 'json';
    });

    for (json in jsons)
    {
      var id = json.entry.name.substring(0, json.entry.name.length - (json.entry.extension.length + 1));
      var data = Json.parse(json.toText());

      noteStyles[id] = new NoteStyle(id, data);
      trace(' NOTESTYLE '.bold().bg_cyan() + ' Registered $id NoteStyle to NoteStyle registry');
    }

    trace(' NOTESTYLE '.bold().bg_cyan() + ' Registered ${[for (i in noteStyles) null].length} NoteStyles');
  }

  public static function queryAssets(id:String):Array<AssetPath>
  {
    var results:Array<AssetPath> = [];

    var noteStyle = noteStyles[id];

    for (j in noteStyle.data.assets.combo.judgements)
    {
      results.push({path: '${j.data.assetPath}.png', type: IMAGE});
    }

    for (n in 0...10)
    {
      results.push({path: '${Reflect.field(noteStyle.data.assets.combo.numbers, 'num$n').assetPath}.png', type: IMAGE});
    }

    results.push({path: '${noteStyle.data.assets.strum.assetPath}.png', type: IMAGE});
    results.push({path: '${noteStyle.data.assets.note.assetPath}.png', type: IMAGE});
    results.push({path: '${noteStyle.data.assets.noteSplashes.assetPath}.png', type: IMAGE});
    results.push({path: '${noteStyle.data.assets.hold.assetPath}.png', type: IMAGE});
    if (noteStyle.data.assets.holdCover.assetPath != null) results.push({path: '${noteStyle.data.assets.holdCover.assetPath}.png', type: IMAGE});
    for (i in ['left', 'down', 'up', 'right'])
    {
      var d = Reflect.field(noteStyle.data.assets.holdCover.data, i);
      results.push({path: '${d.assetPath}.png', type: IMAGE});
    }

    return results;
  }

  public static function cleanup():Void
  {
    for (noteStyle in noteStyles)
    {
      noteStyle.cleanup();
    }
  }
}
