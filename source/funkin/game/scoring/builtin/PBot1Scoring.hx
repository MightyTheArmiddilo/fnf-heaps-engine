package funkin.game.scoring.builtin;

class PBot1Scoring extends ScoringSystem
{
  /**
   * The maximum score a note can receive.
   */
  public final MAX_SCORE:Int = 500;

  /**
   * The offset of the sigmoid curve for the scoring function.
   */
  public final SCORING_OFFSET:Float = 54.99;

  /**
   * The slope of the sigmoid curve for the scoring function.
   */
  public final SCORING_SLOPE:Float = 0.080;

  /**
   * The minimum score a note can receive while still being considered a hit.
   */
  public final MIN_SCORE:Float = 9.0;

  /**
   * The score a note receives when it is missed.
   */
  public final MISS_SCORE:Int = -100;

  /**
   * The score the player receives when ghost tapping.
   */
  public final GHOST_MISS_SCORE:Int = -10;

  /**
   * The threshold at which a note hit is considered perfect and always given the max score.
   */
  public final PERFECT_THRESHOLD:Float = 5.0; // 5ms

  /**
   * The threshold at which a note hit is considered missed.
   * `160ms`
   */
  public final MISS_THRESHOLD:Float = 160.0;

  /**
   * The time within which a note is considered to have been hit with the Killer judgement.
   * `~7.5% of the hit window, or 12.5ms`
   */
  public final KILLER_THRESHOLD:Float = 12.5;

  /**
   * The time within which a note is considered to have been hit with the Sick judgement.
   * `~25% of the hit window, or 45ms`
   */
  public final SICK_THRESHOLD:Float = 45.0;

  /**
   * The time within which a note is considered to have been hit with the Good judgement.
   * `~55% of the hit window, or 90ms`
   */
  public final GOOD_THRESHOLD:Float = 90.0;

  /**
   * The time within which a note is considered to have been hit with the Bad judgement.
   * `~85% of the hit window, or 135ms`
   */
  public final BAD_THRESHOLD:Float = 135.0;

  /**
   * The time within which a note is considered to have been hit with the Shit judgement.
   * `100% of the hit window, or 160ms`
   */
  public final SHIT_THRESHOLD:Float = 160.0;

  /**
   * An array containing which ratings/judgements cause a note splash to play.
   */
  public final SPLASH_RATINGS:Array<String> = ['sick'];

  /**
   * The amount of score the player gains for every second they hold a hold note.
   * A fraction of this value is granted every frame.
   */
  public final SCORE_HOLD_BONUS_PER_SECOND:Float = 250.0;

  /**
   * The amount of score the player loses upon letting go of a hold note, per second remaining.
   */
  public final SCORE_HOLD_DROP_PENALTY_PER_SECOND:Float = -125.0;

  /**
   * The minimum amount of the hold note, in milliseconds, before the player gets penalized for letting go of it early.
   */
  public final HOLD_DROP_GRACE_THRESHOLD_MS:Float = 160.0;

  public function new()
  {
    super('pbot1');
  }

  override public function judgeNote(timing:Float)
  {
    return switch (Math.abs(timing))
    {
      // case(_ <= KILLER_THRESHOLD) => true:
      //   'killer';
      case(_ <= SICK_THRESHOLD) => true:
        'sick';
      case(_ <= GOOD_THRESHOLD) => true:
        'good';
      case(_ <= BAD_THRESHOLD) => true:
        'bad';
      case(_ <= SHIT_THRESHOLD) => true:
        'shit';
      default:
        'miss';
    }
  }

  override public function scoreNote(timing:Float)
  {
    // Absolute value because otherwise late hits are always given the max score.
    var absTiming:Float = Math.abs(timing);

    return switch (absTiming)
    {
      case(_ > MISS_THRESHOLD) => true:
        MISS_SCORE;
      case(_ < PERFECT_THRESHOLD) => true:
        MAX_SCORE;
      default:
        // Fancy equation.
        var factor:Float = 1.0 - (1.0 / (1.0 + Math.exp(-SCORING_SLOPE * (absTiming - SCORING_OFFSET))));

        var score:Int = Std.int(MAX_SCORE * factor + MIN_SCORE);

        score;
    }
  }

  override public function getHitWindow()
  {
    return SHIT_THRESHOLD;
  }

  override public function getGhostPenalty()
  {
    return GHOST_MISS_SCORE;
  }

  override public function getSplashRatings()
  {
    return SPLASH_RATINGS;
  }

  override public function getHoldScoreBonusPerSecond()
  {
    return SCORE_HOLD_BONUS_PER_SECOND;
  }

  override public function getHoldDropPenaltyPerSecond()
  {
    return SCORE_HOLD_DROP_PENALTY_PER_SECOND;
  }

  override public function getHoldDropGraceWindow()
  {
    return HOLD_DROP_GRACE_THRESHOLD_MS;
  }
}
