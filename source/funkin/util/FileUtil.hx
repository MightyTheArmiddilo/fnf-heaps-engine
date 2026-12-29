package funkin.util;

import hxd.Res;
import haxe.io.Path;
import funkin.ui.loading.LoadingScene.AssetType;

/**
 * A util class purposed for various utilities related to
 * files, the file system, and more.
 */
class FileUtil
{
  /**
   * Normalizes a path while also keeping it inside the game folder.
   * 
   * @param path The path to normalize.
   * @param cwd The current working directory if needed. Defaults to `''`
   * @return The normalized path, or `null` if it leaves the folder.
   */
  public static function normalizePath(path:String, cwd:String = ''):Null<String>
  {
    var fullPath = '$cwd/$path';
    var normalized = Path.normalize(fullPath);
    var slashSplit = normalized.split('/');
    for (slash in slashSplit)
      if (slash == '..') return null; // Path points outside of the directory, so let's return null!
    return normalized;
  }

  /**
   * Finds a file by a path and a list of candidate extensions.
   * 
   * @param path The path to the file.
   * @param candidates The possible candidates. Priority follow the order of candidates.
   * @return The resulting path that's found, or null if it doesn't exist.
   */
  public static function findFileByExtension(path:String, candidates:Array<String>):Null<String>
  {
    for (ext in candidates)
    {
      if (Res.loader.exists('$path.$ext')) return '$path.$ext';
    }

    return null;
  }
}
