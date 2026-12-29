package funkin.macro;

@:build(funkin.macro.AppIconBuilder.build())
class AppIcon
{
  static var icon:haxe.io.Bytes;

  public static function getAppIcon():hxd.res.Image
  {
    var entry = new hxd.fs.BytesFileSystem.BytesFileEntry('icon64.png', icon);
    return new hxd.res.Image(entry);
  }
}
