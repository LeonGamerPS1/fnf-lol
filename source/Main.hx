package;


import openfl.display.Sprite;

class Main extends Sprite
{
	public function new()
	{
		super();
		FlxG.signals.preStateSwitch.add(()->{
			Conductor.onBeat.removeAll();
			Conductor.onStep.removeAll();
			Conductor.onMeasure.removeAll();
		});
		addChild(new FlxGame(0, 0, PlayState,240,240));
		
		addChild(new other.FPSExtension(10,3,0xFFFFFFFF));
	}
}
