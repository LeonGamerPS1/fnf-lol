package states;

import backend.Song.SongMap;
import flixel.addons.display.FlxZoomCamera;
import flixel.sound.FlxSoundGroup;

class PlayState extends FlxState
{
	public var strumLines:Array<StrumLine> = [];
	public var downScroll:Bool = true;

	public var uiGroup:FlxContainer;
	public var camHUD:FlxZoomCamera;

	static var song:SongMap;

	public var songSpeed:Float = 1;

	public var inst:FlxSound;
	public var voices:Array<FlxSound> = [];

	public var songOn:Bool = false;
	public var counterOn:Bool = false;

	override public function create()
	{
		super.create();

		song ??= Song.grabSong("bopeebo rumble", "hard");
		Conductor.BPM = song.bpm;
		Conductor.songPosition = -Conductor.beatLength * 5;

		songSpeed = song.speed;

		inst = new FlxSound();
		FlxG.sound.list.add(inst);
		inst.loadStream(Paths.getPath(song.tracks.main, SOUND));

		for (vocal in song.tracks.extra)
		{
			var soundVoc:FlxSound = new FlxSound();
			FlxG.sound.list.add(soundVoc);
			soundVoc.loadStream(Paths.getPath(vocal, SOUND));
			voices.push(soundVoc);
		}

		FlxG.cameras.reset(new FlxZoomCamera(0, 0, FlxG.width, FlxG.height, 1.05));
		FlxG.camera.bgColor = FlxColor.GRAY;

		camHUD = new FlxZoomCamera(0, 0, FlxG.width, FlxG.height, 1);
		camHUD.bgColor = 0x00;
		FlxG.cameras.add(camHUD, false);

		uiGroup = new FlxContainer();
		uiGroup.cameras = [camHUD];
		add(uiGroup);

		var opStrums:StrumLine = new StrumLine(FlxPoint.get(50, downScroll ? FlxG.height - 160 : 50), downScroll);
		strumLines.push(opStrums);
		opStrums.chart = song.strumlines[0];
		opStrums.ID = 0;
		uiGroup.add(opStrums);

		var playerStrums:StrumLine = new StrumLine(FlxPoint.get(FlxG.width / 2 + 50, downScroll ? FlxG.height - 160 : 50), downScroll);
		strumLines.push(playerStrums);
		playerStrums.chart = song.strumlines[1];
		playerStrums.ID = 1;
		uiGroup.add(playerStrums);

		playerStrums.speed = opStrums.speed = songSpeed;
		startCT();
	}

	public function startCT()
	{
		counterOn = true;
	}

	public function startSong()
	{
		songOn = true;
		inst.play();

		for (vocal in voices)
			vocal.play();
	}

	override public function update(elapsed:Float)
	{
		if (counterOn && !songOn)
		{
			Conductor.songPosition += elapsed * 1000;
			if (Conductor.songPosition >= 0)
				startSong();
		}
		else
			Conductor.songPosition = inst.time;

		super.update(elapsed);
	}
}
