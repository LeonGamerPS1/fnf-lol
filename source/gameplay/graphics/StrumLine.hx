package gameplay.graphics;

import backend.Song.StrumLineData;

class StrumLine extends FlxContainer
{
	public var strums:FlxTypedSpriteContainer<StrumSprite>;
	public var notes:FlxTypedContainer<NoteSprite>;
	public var holdNotes:FlxTypedContainer<HoldNote>;
	public var downScroll(default, set):Bool;

	public var chart(default, set):StrumLineData;

	public var speed:Float = 1;

	public function new(pos:FlxPoint, downScroll:Bool = false, ?skin:String = "default")
	{
		super();

		strums = new FlxTypedSpriteContainer(pos.x, pos.y);
		add(strums);

		holdNotes = new FlxTypedContainer();
		add(holdNotes);

		notes = new FlxTypedContainer();
		add(notes);

		this.downScroll = downScroll;

		gen(4);
		pos.put();
	}

	function gen(kc:Int = 4, ?skin:String = "default")
	{
		strums.clear();
		for (kI in 0...kc)
		{
			var strum:StrumSprite = new StrumSprite(kI, skin);
			strum.x = (160 * 0.7) * kI;
			strums.add(strum);
			strum.downScroll = downScroll;
			strum.animation.onFinish.add((animName:String) ->
			{
				if (bot)
					strum.playAnim("static");
			});
		}
	}

	function set_downScroll(value:Bool):Bool
	{
		if (value == downScroll)
			return value;
		for (strum in strums)
			strum.downScroll = value;

		return downScroll = value;
	}

	var noteCounter:Int = 0;

	public var bot = true;

	override function update(elapsed:Float)
	{
		if (chart.notes[noteCounter] != null && chart.notes[noteCounter].time <= Conductor.songPosition + (1500 / speed))
		{
			var data = chart.notes[noteCounter];
			var note:NoteSprite = notes.recycle(NoteSprite);
			note.setup(data, strums.members[data.direction % strums.length].lastStyle);
			if (data.length > 0)
			{
				var hold:HoldNote = holdNotes.recycle(HoldNote);
				note.holdNote = hold;
				hold.setup(note);
			}

			sortNotes();

			noteCounter++;
		}

		notes.forEachAlive((note:NoteSprite) ->
		{
			var strum:StrumSprite = strums.members[note.data.direction % strums.length];

			if (note.data.time <= Conductor.songPosition)
			{
				strum.playAnim('confirm', true);
				note.hit = true;
				note.visible = false;
			}

			var distance:Float = (note.data.time - Conductor.songPosition) * (Constants.pixelPerMS * speed);
			if (note.hit)
				distance = 0;

			note.x = strum.x + (strum.width / 2 - note.width / 2);
			note.y = strum.y + (strum.height / 2 - note.height / 2) + (distance * (strum.downScroll ? -1 : 1));
			note.alpha = strum.alpha;
			note.speed = speed;
			note.downScroll = strum.downScroll;

			if (note.hit && note.data.time <= Conductor.songPosition - note.data.length)
			{
				note.kill();
				if (note.holdNote != null)
					note.holdNote.kill();
			}
		});
		super.update(elapsed);
	}

	public function sortNotes()
	{
		notes.sort(sortNotesByTimeHelper);
	}

	inline public static function sortNotesByTimeHelper(Order:Int, n1:NoteSprite, n2:NoteSprite)
		return Song.noteDataSort(n1.data, n2.data);

	public var clearNotesOnChartSwitch:Bool = true;

	function set_chart(value:StrumLineData):StrumLineData
	{
		if (clearNotesOnChartSwitch)
		{
			for (note in notes.members.concat(cast holdNotes.members))
				note.kill();
		}
		noteCounter = 0;
		return chart = value;
	}
}
