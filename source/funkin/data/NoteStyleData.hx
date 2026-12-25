package funkin.data;

import funkin.data.AnimationData.UnnamedAnimationData;

/**
 * A structure defining data for a NoteStyle.
 */
typedef NoteStyleData =
{
  /**
   * The version of NoteStyleData this is.
   * 
   * Currently `1.0.0`.
   */
  var version:String;

  /**
   * The display name for this NoteStyle.
   */
  var name:String;

  /**
   * The author(s) of this NoteStyle's graphics.
   */
  var author:String;

  /**
   * Whether this NoteStyle uses pixel graphics.
   */
  var ?pixel:Bool;

  @:inheritDoc(NoteStyleAssetData)
  var assets:NoteStyleAssetsData;
}

/**
 * Data for assets related to a NoteStyle.
 */
typedef NoteStyleAssetsData =
{
  @:inheritDoc(StrumAssetData)
  var strum:NoteStyleAssetData<StrumAssetData>;

  @:inheritDoc(NoteAssetData)
  var note:NoteStyleAssetData<NoteAssetData>;

  @:inheritDoc(HoldNoteAssetData)
  var hold:NoteStyleAssetData<HoldNoteAssetData>;

  @:inheritDoc(HoldCoverAssetData)
  var holdCover:NoteStyleAssetData<HoldCoverAssetData>;

  @:inheritDoc(NoteSplashData)
  var noteSplashes:NoteStyleAssetData<NoteSplashData>;

  @:inheritDoc(NoteStyleComboData)
  var combo:NoteStyleComboData;
}

/**
 * Data for a NoteStyle's asset.
 */
typedef NoteStyleAssetData<T> =
{
  /**
   * The path to this asset's data files.
   */
  var assetPath:String;

  /**
   * The transparency of this asset.
   */
  var ?alpha:Float;

  /**
   * The (x, y) scale of this asset.
   */
  var ?scale:Array<Float>;

  /**
   * The (x, y) offsets of this asset,
   */
  var ?offsets:Array<Float>;

  /**
   * The unique data for this asset.
   */
  var data:T;
}

/**
 * Data for a NoteStyle's strumline assets.
 */
typedef StrumAssetData =
{
  var left:StrumNoteAssetData;
  var down:StrumNoteAssetData;
  var up:StrumNoteAssetData;
  var right:StrumNoteAssetData;
}

/**
 * Data for a NoteStyle's strumline note assets.
 */
typedef StrumNoteAssetData =
{
  /**
   * The static animation for a strumline note where nothing is happening.
   */
  var idle:UnnamedAnimationData;

  /**
   * When the player presses the key but there is no note to hit.
   */
  var press:UnnamedAnimationData;

  /**
   * When the player presses the key and hits a note.
   */
  var confirm:UnnamedAnimationData;

  /**
   * When the player holds a hold note.
   */
  var confirmHold:UnnamedAnimationData;
}

/**
 * Data for a NoteStyle's note assets.
 */
typedef NoteAssetData =
{
  var left:UnnamedAnimationData;
  var down:UnnamedAnimationData;
  var up:UnnamedAnimationData;
  var right:UnnamedAnimationData;
}

/**
 * Data for a NoteStyle's hold cover assets.
 */
typedef HoldCoverAssetData =
{
  /**
   * Whether these assets are used/exist.
   */
  var enabled:Bool;

  var left:HoldCoverDirectionData;
  var down:HoldCoverDirectionData;
  var up:HoldCoverDirectionData;
  var right:HoldCoverDirectionData;
};

/**
 * Data for a NoteStyle's singular hold cover assets.
 */
typedef HoldCoverDirectionData =
{
  /**
   * An optional second path to this asset's data files.
   */
  var assetPath:String;

  /**
   * The animation that occurs when a hold cover spawns in.
   */
  var start:UnnamedAnimationData;

  /**
   * The animation that plays for a majority of a hold cover's lifespan.
   */
  var hold:UnnamedAnimationData;

  /**
   * The animation that plays before a hold cover dies.
   */
  var end:UnnamedAnimationData;
}

typedef HoldNoteAssetData = {}

/**
 * Data for a NoteStyle's note splash assets.
 */
typedef NoteSplashData =
{
  /**
   * Whether these assets are used/exist.
   */
  var enabled:Bool;

  /**
   * The target framerate for these assets.
   */
  var framerate:Int;

  /**
   * The variance in the framerate for these assets.
   */
  var framerateVariance:Int;

  var left:Array<UnnamedAnimationData>;
  var down:Array<UnnamedAnimationData>;
  var up:Array<UnnamedAnimationData>;
  var right:Array<UnnamedAnimationData>;
}

/**
 * Data for a NoteStyle's combo assets.
 */
typedef NoteStyleComboData =
{
  /**
   * An array of judgements for these assets.
   */
  var judgements:Array<NoteStyleJudgementData>;

  @:inheritDoc(ComboNumbers)
  var numbers:ComboNumbers;
}

/**
 * Data for a NoteStyle's judgement assets.
 */
typedef NoteStyleJudgementData =
{
  /**
   * The name/id for this judgement.
   */
  var id:String;

  @:inheritDoc(NoteStyleAssetData)
  var data:NoteStyleAssetData<JudgementAssetData>;
}

typedef JudgementAssetData = {}

/**
 * A collection of data for a NoteStyle's combo number assets.
 * 
 * Goes from num0 -> num9.
 */
typedef ComboNumbers =
{
  @:inheritDoc(NoteStyleAssetData)
  var num0:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num1:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num2:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num3:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num4:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num5:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num6:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num7:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num8:NoteStyleAssetData<ComboNumberAssetData>;
  @:inheritDoc(NoteStyleAssetData)
  var num9:NoteStyleAssetData<ComboNumberAssetData>;
}

typedef ComboNumberAssetData = {}
