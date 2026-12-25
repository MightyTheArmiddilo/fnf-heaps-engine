package funkin.data;

/**
 * UnnamedAnimationData but with a name.
 */
typedef AnimationData =
{
  > UnnamedAnimationData,

  /**
   * The animation's name.
   */
  var ?name:String;
}

/**
 * A structure defining data for an animation.
 */
typedef UnnamedAnimationData =
{
  /**
   * The prefix this animation uses to get its frames.
   */
  var prefix:String;

  /**
   * A 2-length array defining offsets for this animation.
   */
  var ?offsets:Array<Float>;

  /**
   * If this animation should loop after finishing.
   */
  var ?loop:Bool;

  /**
   * A 2-length array defining which axises (x, y) are flipped for this animation.
   */
  var ?flip:Array<Bool>;

  /**
   * The frameRate (FPS) that this animation runs at.
   */
  var ?frameRate:Int;

  /**
   * An array defining frames to run through.
   */
  var ?indices:Array<Int>;

  /**
   * An animate atlas exclusive field for if the animation can be found with a symbol
   * or a frame label.
   */
  var ?animType:String;

  /**
   * Determines what rendering type this animation uses.
   * 
   * Currently only has Sparrow Atlas support, but other planned types include:
   *  - Packer Atlas
   *  - JSON Atlas
   *  - Animate Texture Atlas
   */
  var ?renderType:String;
}
