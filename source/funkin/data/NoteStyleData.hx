package funkin.data;

import funkin.data.AnimationData.UnnamedAnimationData;

typedef NoteStyleData =
{
  var version:String;

  var name:String;

  var author:String;

  var ?pixel:Bool;

  var assets:NoteStyleAssetsData;
}

typedef NoteStyleAssetsData =
{
  var strum:NoteStyleAssetData<StrumAssetData>;

  var note:NoteStyleAssetData<NoteAssetData>;

  var hold:NoteStyleAssetData<HoldNoteAssetData>;

  var holdCover:NoteStyleAssetData<HoldCoverAssetData>;

  var noteSplashes:NoteStyleAssetData<NoteSplashData>;

  var combo:NoteStyleComboData;
}

typedef NoteStyleAssetData<T> =
{
  var assetPath:String;

  var ?alpha:Float;

  var ?scale:Array<Float>;

  var ?offsets:Array<Float>;

  var data:T;
}

typedef StrumAssetData =
{
  var left:StrumNoteAssetData;
  var down:StrumNoteAssetData;
  var up:StrumNoteAssetData;
  var right:StrumNoteAssetData;
}

typedef StrumNoteAssetData =
{
  var idle:UnnamedAnimationData;
  var press:UnnamedAnimationData;
  var confirm:UnnamedAnimationData;
  var confirmHold:UnnamedAnimationData;
}

typedef NoteAssetData =
{
  var left:UnnamedAnimationData;
  var down:UnnamedAnimationData;
  var up:UnnamedAnimationData;
  var right:UnnamedAnimationData;
}

typedef HoldCoverAssetData =
{
  var enabled:Bool;
  var left:HoldCoverDirectionData;
  var down:HoldCoverDirectionData;
  var up:HoldCoverDirectionData;
  var right:HoldCoverDirectionData;
};

typedef HoldCoverDirectionData =
{
  var assetPath:String;
  var start:UnnamedAnimationData;
  var hold:UnnamedAnimationData;
  var end:UnnamedAnimationData;
}

typedef HoldNoteAssetData = {}

typedef NoteSplashData =
{
  var enabled:Bool;

  var framerate:Int;

  var framerateVariance:Int;

  var left:Array<UnnamedAnimationData>;
  var down:Array<UnnamedAnimationData>;
  var up:Array<UnnamedAnimationData>;
  var right:Array<UnnamedAnimationData>;
}

typedef NoteStyleComboData =
{
  var judgements:Array<NoteStyleJudgementData>;

  var numbers:ComboNumbers;
}

typedef NoteStyleJudgementData =
{
  var id:String;
  var data:NoteStyleAssetData<JudgementAssetData>;
}

typedef JudgementAssetData = {}

typedef ComboNumbers =
{
  var num0:NoteStyleAssetData<ComboNumberAssetData>;
  var num1:NoteStyleAssetData<ComboNumberAssetData>;
  var num2:NoteStyleAssetData<ComboNumberAssetData>;
  var num3:NoteStyleAssetData<ComboNumberAssetData>;
  var num4:NoteStyleAssetData<ComboNumberAssetData>;
  var num5:NoteStyleAssetData<ComboNumberAssetData>;
  var num6:NoteStyleAssetData<ComboNumberAssetData>;
  var num7:NoteStyleAssetData<ComboNumberAssetData>;
  var num8:NoteStyleAssetData<ComboNumberAssetData>;
  var num9:NoteStyleAssetData<ComboNumberAssetData>;
}

typedef ComboNumberAssetData = {}
