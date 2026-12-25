package funkin.util;

class NumberUtil
{
  public static function formatNumber(number:Float, commas:Bool = true):String
  {
    var str = Std.string(number);
    var neg = number < 0;
    if (neg) str = str.substring(1);
    var decimals = str.indexOf('.') > -1 ? str.substring(str.indexOf('.'), str.length) : '';
    var whole = str.indexOf('.') > -1 ? str.substring(0, str.indexOf('.')) : str;

    var places = whole.split('');
    places.reverse();
    var formatted:Array<String> = [];
    for (p in 0...places.length)
    {
      formatted.push(places[p]);
      if ((p + 1) % 3 == 0 && p < places.length - 1) formatted.push(commas ? ',' : '.');
    }

    formatted.reverse();

    return (neg ? '-' : '') + formatted.join('') + decimals;
  }
}
