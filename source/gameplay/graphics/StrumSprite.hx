package gameplay.graphics;

class StrumSprite extends FlxSprite
{
	public var data:Int = 0;

	public function new(data:Int = 0, style:String = "default")
	{
		super();
		this.data = data;
		reloadStyle(style);
	}

	public var lastStyle:String = null;
	public var lastSkin:NoteSkin;

	public var downScroll:Bool = false;

	public static var directions:Array<String> = ['Left', 'Down', 'Up', 'Right'];

	public function reloadStyle(style:String)
	{
		lastSkin = null;
		lastSkin = new NoteSkin(Yaml.parse(openfl.Assets.getText(Paths.getPath("images/skins/" + style + '/meta.yaml', TEXT))));

		frames = Paths.getSparrowAtlas('skins/$style/' + lastSkin.strumlineSheet);
		scale.set(lastSkin.scale, lastSkin.scale);
		antialiasing = lastSkin.antialiasing;

		var dir = directions[data];
		animation.addByPrefix('static', 'static$dir', lastSkin.fps);
		animation.addByPrefix('press', 'press$dir', lastSkin.fps, false);
		animation.addByPrefix('confirm', 'confirm$dir', lastSkin.fps, false);
		animation.addByPrefix('confirmHold', 'confirmHold$dir', lastSkin.fps, false);

		playAnim("static");
		scale.set(lastSkin.scale, lastSkin.scale);
		updateHitbox();
		playAnim('static');
	}

	public function playAnim(anim:String, ?force:Bool = false)
	{
		animation.play(anim, force);

		centerOffsets();
		centerOrigin();
	}
}
