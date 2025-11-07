package gameplay;

class NoteSkin
{
	public var scale:Float = 0.7;
	public var fps:Float = 24;
	public var antialiasing:Bool = true;

	public var holdNotePath:String = "NOTE_hold_assets";
	public var noteSheet:String = "notes";
	public var strumlineSheet:String = "noteStrumline";
	public var noteSplashSheet:String = "noteSplashes";
	

	public var extraData:Map<String, Dynamic> = new Map();

	public function new(rawData:Dynamic)
	{
		if (rawData == null || !Reflect.isObject(rawData))
			return;

		for (field in Reflect.fields(rawData))
		{
			var value = Reflect.getProperty(rawData, field);
			if (Reflect.hasField(this, field) && value != null)
				Reflect.setProperty(this, field, value);
			else if (!Reflect.hasField(this, field))
				extraData.set(field, value);
		}
	}
}
