package funkin.util;

#if FEATURE_YURI
import haxe.Http;

class YuriUtil
{
  public static final YURI_LINK:String = 'https://yxtwitter.com/';

  public static function getRandomImage():String
  {
    var req = getRequest();

    var xml:Xml = Xml.parse(req);

    var imgUrl = getImage(xml);

    return imgUrl;
  }

  public static function getTileByImage(url:String):Null<hxd.res.Any>
  {
    var req = new Http(url);
    var res:hxd.res.Any;
    var err:Bool = false;

    req.onBytes = b -> {
      res = hxd.res.Any.fromBytes(url, b);
    }

    req.onError = m -> {
      trace('Error on loading image: $m');
      err = true;
    }

    req.request();

    if (err) return null;

    return res;
  }

  public static function getRequest():String
  {
    return Http.requestUrl(YURI_LINK);
  }

  public static function getImage(xml:Xml):String
  {
    for (node in xml.iterator())
    {
      if (node.nodeType != Element) continue;
      if (node.nodeName != 'html') continue;
      for (node in node.iterator())
      {
        if (node.nodeType != Element) continue;
        if (node.nodeName != 'body') continue;
        for (node in node.iterator())
        {
          if (node.nodeType != Element) continue;
          if (node.nodeName != 'div') continue;
          for (node in node.iterator())
          {
            if (node.nodeType != Element) continue;
            if (node.nodeName != 'img') continue;
            return node.get('src');
          }
        }
      }
    }
    return '';
  }
}
#end
