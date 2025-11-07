package gameplay.graphics;

import flixel.animation.FlxAnimation;
import flixel.graphics.frames.FlxFrame;

class HoldNote extends FlxSprite
{
	var parent:NoteSprite;

	public static var holdInts = [0, 2, 4, 6];
	public static var endInts = [1, 3, 5, 7];

	public var tailFrame:FlxFrame;

	public function setup(parent:NoteSprite)
	{
		this.parent = parent;
		loadGraphic(Paths.image('skins/${parent.lastStyle}/${parent.lastSkin.holdNotePath}'));
		loadGraphic(Paths.image('skins/${parent.lastStyle}/${parent.lastSkin.holdNotePath}'), true, Math.floor(width / 8), Math.floor(height));

		animation.add('hold', [holdInts[parent.data.direction % holdInts.length]], 24);
		animation.add('end', [endInts[parent.data.direction % endInts.length]], 24);
		animation.play('hold');
		scale.copyFrom(parent.scale);
		updateHitbox();
		centerOffsets();
		centerOrigin();
		origin.y = offset.y = 0;

		antialiasing = parent.antialiasing;

		if (animation.getByName("end") != null)
		{
			var anim:FlxAnimation = animation.getByName("end");
			tailFrame = frames.frames[anim.frames[anim.curFrame]];
		}
	}

	public var renderHeight:Float = 0;

	public function updateVisuals()
	{
		if (parent != null)
		{
			origin.y = offset.y = 0;
			if (parent.downScroll)
				angle = 180;
			y = parent.y + parent.height / 2;
			x = parent.x + (parent.width / 2 - width / 2);
			alpha = parent.alpha;

			var msHeight:Float = parent.data.length;
			if (parent.hit)
				msHeight += (parent.data.time - Conductor.songPosition);
			renderHeight = msHeight * Constants.pixelPerMS * parent.speed;

			height = renderHeight;
			scale.y = renderHeight / frameHeight;
		}
	}

	override function kill()
	{
		if (parent != null)
			parent.holdNote = null;
		parent = null;

		super.kill();
	}

	override function drawComplex(drawCam:FlxCamera)
	{
		if (tailFrame != null)
			drawTailComplex(drawCam);

		super.drawComplex(drawCam);
	}

	function drawTailComplex(camera:FlxCamera):Void
	{
        var oldScaleY = scale.y;
        scale.y = scale.x;
		final frame = tailFrame;
		final matrix = this._matrix;
		frame.prepareMatrix(matrix, FlxFrameAngle.ANGLE_0, checkFlipX(), checkFlipY());
		matrix.translate(-origin.x, -origin.y);
		matrix.scale(scale.x, scale.y);

		var height = height;
		if(angle == 180)
			height = -height;
		if (bakedRotationAngle <= 0)
		{
			updateTrig();
			if (angle != 0)
				matrix.rotateWithTrig(_cosAngle, _sinAngle);
		}

        y += height;
		getScreenPosition(_point, camera).subtract(offset);
		_point.add(origin.x, origin.y); 



		matrix.translate(_point.x, _point.y);

		if (isPixelPerfectRender(camera))
		{
			matrix.tx = Math.floor(matrix.tx);
			matrix.ty = Math.floor(matrix.ty);
		}

		camera.drawPixels(frame, framePixels, matrix, colorTransform, blend, antialiasing, shader);
        y -= height;
        scale.y = oldScaleY;
	}
 }
