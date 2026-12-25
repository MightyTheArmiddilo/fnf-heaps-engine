package funkin.game.scoring;

import funkin.util.macro.ClassMacro;

class Scoring
{
  public static var systems:Map<String, ScoringSystem> = [];

  public static function initialize():Void
  {
    var classes = ClassMacro.listSubclassesOf(ScoringSystem);

    for (cls in classes)
    {
      if (cls == null) continue;
      var inst = Type.createInstance(cls, []);
      if (inst == null || inst.id == null) continue;
      addSystem(inst.id, inst);
    }
  }

  public static function addSystem(id:String, system:ScoringSystem):Void
  {
    systems[id] = system;
  }

  public static function getSystem(id:String):ScoringSystem
  {
    return systems[id] ?? getSystem('pbot1');
  }

  public static function judgeNote(timing:Float, systemId:String):String
  {
    return getSystem(systemId).judgeNote(timing);
  }

  public static function scoreNote(timing:Float, systemId:String):Int
  {
    return getSystem(systemId).scoreNote(timing);
  }

  public static function getHitWindow(systemId:String):Float
  {
    return getSystem(systemId).getHitWindow();
  }

  public static function getGhostPenalty(systemId:String):Float
  {
    return getSystem(systemId).getGhostPenalty();
  }

  public static function getSplashRatings(systemId:String):Array<String>
  {
    return getSystem(systemId).getSplashRatings();
  }

  public static function getHoldScoreBonusPerSecond(systemId:String):Float
  {
    return getSystem(systemId).getHoldScoreBonusPerSecond();
  }

  public static function getHoldDropPenaltyPerSecond(systemId:String):Float
  {
    return getSystem(systemId).getHoldDropPenaltyPerSecond();
  }

  public static function getHoldDropGraceWindow(systemId:String):Float
  {
    return getSystem(systemId).getHoldDropGraceWindow();
  }
}
