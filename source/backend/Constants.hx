package backend;

class Constants
{
	public static final EXT_SOUND = #if web "mp3" #else "ogg" #end;

	/**
	 * The file extension used when loading video files.
	 */
	public static final EXT_VIDEO = "mp4";

	/**
	 * The file extension used when loading image files.
	 */
	public static final EXT_IMAGE = "png";

	/**
	 * The file extension used when loading data files.
	 */
	public static final EXT_DATA = "json";

	public static final pixelPerMS:Float = 0.45;
}
