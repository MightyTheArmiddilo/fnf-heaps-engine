package funkin.game.scoring;

// ClassMacro doesn't like trying to find sub modules so I can't put this in Scoring.hx

/**
 * This is the base class for custom scoring systems to extend.
 * 
 * See `PBot1Scoring.hx` for more info on scoring systems.
 */
@:keepSub
class ScoringSystem
{
  public final id:Null<String>;

  public function new(id:Null<String>)
  {
    this.id = id;
  }

  public function judgeNote(timing:Float):String
  {
    return null;
  }

  public function scoreNote(timing:Float):Int
  {
    return 0;
  }

  public function getHitWindow():Float
  {
    return 0;
  }

  public function getGhostPenalty():Float
  {
    return 0;
  }

  public function getSplashRatings():Array<String>
  {
    return [];
  }

  public function getHoldScoreBonusPerSecond():Float
  {
    return 0;
  }

  public function getHoldDropPenaltyPerSecond():Float
  {
    return 0;
  }

  public function getHoldDropGraceWindow():Float
  {
    return 0;
  }
}
