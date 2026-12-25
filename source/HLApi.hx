package;

extern class HLApi
{
  @:hlNative("?std", "resolve_type") static function resolveTypeDyn(t:hl.Type, gt:hl.Type):Dynamic;
  @:hlNative("?std", "load_plugin") private static function _loadPlugin(file:hl.Bytes):Bool;
  static inline function loadPlugin(file:String):Bool
  {
    return _loadPlugin(@:privateAccess file.bytes);
  }
}
