package funkin.graphics;

import funkin.util.interfaces.IKeyReciever;
import h2d.Object;

class InputObject extends Object implements IKeyReciever
{
  public function new(?parent:Object)
  {
    super(parent);

    initKeyEvents();
  }

  public function keyDown(event:ControlEvent):Void {}

  public function keyUp(event:ControlEvent):Void {}

  public function keyPush(event:ControlEvent):Void {}

  public function mousePush(event:ControlEvent):Void {}

  public function mouseRelease(event:ControlEvent):Void {}

  public function mouseReleaseOutside(event:ControlEvent):Void {}

  public function mouseWheel(event:ControlEvent):Void {}

  public function initKeyEvents()
  {
    Input.keyDown.add(keyDown);
    Input.keyUp.add(keyUp);
    Input.keyPress.add(keyPush);
    Input.mousePush.add(mousePush);
    Input.mouseRelease.add(mouseRelease);
    Input.mouseReleaseOutside.add(mouseReleaseOutside);
    Input.mouseWheel.add(mouseWheel);
  }
}
