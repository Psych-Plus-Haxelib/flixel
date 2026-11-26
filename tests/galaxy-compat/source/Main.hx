package;
import flixel.FlxGame;
import flixel.FlxState;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.ui.FlxUI;
import flixel.graphics.tile.FlxDrawTrianglesItem;
import flixel.graphics.tile.FlxDrawTrianglesItem.DrawData;
import flixel.text.FlxInputText;
import flixel.tweens.FlxEase;
import openfl.display.Sprite;
class Main extends Sprite {
 public function new() { super(); addChild(new FlxGame(320, 240, SmokeState)); }
}
class SmokeState extends FlxState {
 static function check(ok:Bool, name:String):Void {
  if (!ok) throw 'FAIL: ' + name;
  Sys.println('PASS: ' + name);
 }
 override function create():Void {
  super.create();
  var input = new FlxInputText(5, 5, 100, "test");
  add(input);
  check(input.text == "test", "modern input text");
  var tabGroup = new FlxUI();
  var tabInput = new FlxInputText(10, 10, 70, "song", 8);
  tabGroup.add(tabInput);
  tabInput.text = "edited song";
  check(tabGroup.members.indexOf(tabInput) >= 0 && tabInput.text == "edited song", "modern input inside FlxUI group");
  tabGroup.destroy();
  var sprite = new FlxSprite();
  sprite.colorTransform = new openfl.geom.ColorTransform(0.5, 1, 1, 1);
  check(sprite.colorTransform.redMultiplier == 0.5, "custom color transform setter");
  add(sprite);
  check(Math.abs(FlxEase.outInQuad(0.0)) < 0.0001 && Math.abs(FlxEase.outInQuad(1.0) - 1) < 0.0001, "fork easing endpoints");
  check(FlxG.gyroscope != null, "gyro initialized");
  check(FlxG.touches.flickManager != null, "flick manager initialized");
  var flick = FlxG.touches.flickManager;
  flick.initFlick(-1, flixel.math.FlxPoint.get(20, 30));
  check(flick.initialized, "flick starts");
  flick.destroy();
  check(!flick.initialized, "flick resets");
  FlxG.sound.volume = 0.2;
  var volumeEvents = 0;
  FlxG.sound.onVolumeChange.add(_ -> volumeEvents++);
  FlxG.sound.volume = 0.4;
  check(volumeEvents == 1, "single volume signal");
  check(FlxG.sound.logToLinear(0.25) == 0.25, "fork volume compatibility");
  var item = new FlxDrawTrianglesItem();
  var vertices = new DrawData<Float>();
  for (value in [0., 0., 10., 0., 0., 10.]) vertices.push(value);
  var indices = new DrawData<Int>();
  for (value in [0, 1, 2]) indices.push(value);
  var uvs = new DrawData<Float>();
  for (value in [0., 0., 1., 0., 0., 1.]) uvs.push(value);
  check(item.borrowTriangles(vertices, indices, uvs, [1., 1., 1.]), "borrow geometry");
  check(item.numTriangles == 1, "borrowed triangle count");
  item.reset();
  check(vertices.length == 6 && indices.length == 3 && uvs.length == 6, "borrowed geometry not mutated");
  check(item.numTriangles == 0, "reset triangle count");
  item.addTriangles(vertices, indices, uvs, null, null, null, null, [1., 2., 3., 4., 5., 6., 7., 8.]);
  check(item.numTriangles == 1, "added triangle count");
  check((@:privateAccess item.gpuMeta0).length == 12 && (@:privateAccess item.gpuMeta1).length == 12, "gpu metadata per vertex");
  check((@:privateAccess item.alphas).length == 3, "single alpha per vertex");
  item.addTriangles(vertices, indices, uvs, null, null, null, null, [1., 2., 3., 4., 5., 6., 7., 8.]);
  check(item.numTriangles == 2 && (@:privateAccess item.gpuMeta0).length == 24, "gpu metadata across batches");
  check((@:privateAccess item.alphas).length == 6, "alpha across batches");
  item.dispose();
  Sys.println("SMOKE COMPLETE");
 }
}
