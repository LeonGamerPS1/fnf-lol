package gameplay.graphics;

import backend.Song.NoteData;

class NoteSprite extends FlxSprite
{
	public var data:NoteData;
	public var holdNote:HoldNote;

	public function new(data:NoteData, style:String = "default")
	{
		super();
		this.data = data;
		reloadStyle(style);
	}

	public var lastStyle:String = null;
	public var lastSkin:NoteSkin;

	public var downScroll:Bool = false;
	public var hit:Bool = false;
	public var speed:Float = 1;

	

	public function setup(data:NoteData, skin:String = "default")
	{
		lastSkin = null;
		lastStyle = null;
		downScroll = false;
		hit = false;
        visible = true;
	

		this.data = data;
		reloadStyle(skin);
	}

	public function reloadStyle(style:String)
	{
		if (data == null)
			return;
		lastStyle = style;
		lastSkin = null;
		lastSkin = new NoteSkin(Yaml.parse(openfl.Assets.getText(Paths.getPath("images/skins/" + style + '/meta.yaml', TEXT))));

		frames = Paths.getSparrowAtlas('skins/$style/' + lastSkin.noteSheet);
		scale.set(lastSkin.scale, lastSkin.scale);
		antialiasing = lastSkin.antialiasing;

		var dir = StrumSprite.directions[data.direction];
		animation.addByPrefix('static', 'note$dir', lastSkin.fps);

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

	override function update(elapsed:Float) {
		if(holdNote != null)
			holdNote.updateVisuals();
		super.update(elapsed);
	}
}
