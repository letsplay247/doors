package objects;

#if (VIDEOS_ALLOWED && (js && html5))

// HTML5 implementation using OpenFL Video + NetStream
import flixel.FlxSprite;
import flixel.FlxG;
import flixel.util.FlxSignal;
import flixel.util.FlxTimer;
import openfl.Lib;
import openfl.media.Video;
import openfl.net.NetConnection;
import openfl.net.NetStream;
import openfl.events.NetStatusEvent;

class DoorsVideoSprite extends FlxSprite {
	public static function init() {}

	public static var _videos:Array<DoorsVideoSprite> = [];

	public static final LOOPING:String = ':input-repeat=65535';
	public static final MUTED:String = ':no-audio';

	public final onFinish:FlxSignal = new FlxSignal();
	public final onReady:FlxSignal = new FlxSignal();
	public final onStart:FlxSignal = new FlxSignal();

	public var bitmap:Dynamic = null;
	private var wasPlaying:Bool = false;
	private var _preloaded:Bool = false;
	private var _destroyOnFinish:Bool = true;
	private var _muted:Bool = false;
	private var _looping:Bool = false;
	private var _videoPath:String = '';
	private var _playing:Bool = false;
	private var _finished:Bool = false;
	private var _destroyed:Bool = false;

	private var _video:Video;
	private var _nc:NetConnection;
	private var _ns:NetStream;

	public function new(x:Float = 0, y:Float = 0, destroyOnFinish:Bool = true):Void {
		super(x, y);
		_destroyOnFinish = destroyOnFinish;
		_videos.push(this);
	}

	public function preload(path:Dynamic, ?options:Array<String>):DoorsVideoSprite {
		var stringPath:String = Std.string(path);

		// resolve path and extension
		if (!stringPath.endsWith('.mp4') && !stringPath.endsWith('.mov')) {
			for (ext in ['mp4', 'mov']) {
				final fullPath = 'assets/videos/$stringPath.$ext';
				if (openfl.utils.Assets.exists(fullPath, null)) {
					stringPath = fullPath;
					break;
				}
			}
		}

		_videoPath = stringPath;

		// parse options
		if (options != null) {
			for (opt in options) {
				if (opt == MUTED) _muted = true;
				if (opt == LOOPING) _looping = true;
			}
		}

		// Set up OpenFL NetConnection (null = local/HTTP playback)
		_nc = new NetConnection();
		_nc.connect(null);

		// Set up NetStream
		_ns = new NetStream(_nc);

		// Client object for metadata and play status callbacks
		var self = this;
		_ns.client = {
			onMetaData: function(data:Dynamic):Void {
				self._preloaded = true;
				self.onReady.dispatch();
			},
			onPlayStatus: function(data:Dynamic):Void {
				if (Reflect.field(data, "code") == "NetStream.Play.Complete") {
					self._onVideoEnd();
				}
			}
		};

		// Listen for NetStatus events (fallback for finish detection)
		_ns.addEventListener(NetStatusEvent.NET_STATUS, _onNetStatus);

		// Create OpenFL Video display object and attach stream
		_video = new Video();
		_video.attachNetStream(_ns);

		return this;
	}

	private function _onNetStatus(e:NetStatusEvent):Void {
		if (_destroyed) return;
		var code = Reflect.field(e.info, "code");
		if (code == "NetStream.Play.Stop" && !_looping) {
			_onVideoEnd();
		}
	}

	private function _onVideoEnd():Void {
		if (_finished || _destroyed) return;
		_finished = true;
		_playing = false;
		onFinish.dispatch();
		if (_destroyOnFinish && !_destroyed) {
			destroy();
		}
	}

	public function playVideo():Void {
		if (_ns == null || _video == null || _destroyed) return;
		FlxTimer.wait(0, function() {
			// Add video to the OpenFL stage so it renders on top
			Lib.current.stage.addChild(_video);

			// Size to fill the game area
			_video.width = Lib.current.stage.stageWidth;
			_video.height = Lib.current.stage.stageHeight;
			_video.x = 0;
			_video.y = 0;

			// Start playback
			_ns.play(_videoPath);

			if (_muted) {
				_ns.soundTransform = new openfl.media.SoundTransform(0);
			}

			_playing = true;
			visible = true;
			onStart.dispatch();
		});
	}

	public function pause():Void {
		if (_ns != null && _playing) {
			_ns.pause();
			wasPlaying = true;
		}
	}

	public function resume():Void {
		if (_ns != null && wasPlaying) {
			_ns.resume();
			wasPlaying = false;
		}
	}

	override public function update(elapsed:Float):Void {
		super.update(elapsed);
	}

	override function destroy():Void {
		if (_destroyed) return;
		_destroyed = true;
		_playing = false;

		if (_ns != null) {
			_ns.removeEventListener(NetStatusEvent.NET_STATUS, _onNetStatus);
			_ns.close();
			_ns = null;
		}

		_nc = null;

		if (_video != null) {
			if (_video.parent != null) {
				_video.parent.removeChild(_video);
			}
			_video = null;
		}

		onReady.removeAll();
		onFinish.removeAll();
		onStart.removeAll();

		_videos.remove(this);
		super.destroy();
	}
}

#elseif (VIDEOS_ALLOWED && sys)

import hxvlc.util.Location;
import flixel.util.FlxSignal;
import hxvlc.flixel.FlxVideoSprite;
import sys.FileSystem;

// code made by @FixedData

class DoorsVideoSprite extends FlxVideoSprite {
	public static function init() {
		hxvlc.util.Handle.init(['--no-lua']);
	}

	public static var _videos:Array<DoorsVideoSprite> = [];

	public static final LOOPING:String = ':input-repeat=65535';
	public static final MUTED:String = ':no-audio';

	public final onFinish:FlxSignal = new FlxSignal();
	public final onReady:FlxSignal = new FlxSignal();
	public final onStart:FlxSignal = new FlxSignal();

	private var wasPlaying:Bool = false;

	public function new(x:Float = 0, y:Float = 0, destroyOnFinish:Bool = true):Void {
		super(x, y);

		if (bitmap != null) {
			bitmap.onFormatSetup.add(onReady.dispatch, false);
			bitmap.onEndReached.add(onFinish.dispatch, false);

			bitmap.onOpening.add(() -> {
				if (!_preloaded)
					onStart.dispatch();
			}, false);

			if (destroyOnFinish)
				bitmap.onEndReached.add(this.destroy, true, -9999);
		}
		_videos.push(this);
	}

	public function preload(path:Location, ?options:Array<String>):DoorsVideoSprite {
		if (path is String) {
			var stringPath:String = cast path;
			if (!stringPath.endsWith('.mp4') && !stringPath.endsWith('.mov')) {
				var found = false;
				for (ext in ['mp4', 'mov']) {
					final fullPath = 'assets/videos/$stringPath.$ext';
					if (FileSystem.exists(fullPath)) {
						stringPath = fullPath;
						found = true;
						break;
					}
				}
				if (found)
					path = stringPath;
			}
		}

		if (load(path, options)) {
			_preloaded = true;

			if (play()) {
				pause();
				visible = false;
				if (bitmap != null)
					bitmap.time = 0;
			}
		}

		return this;
	}

	public function playVideo():Void {
		FlxTimer.wait(0, _preloaded ? _preloadPlay : play);
	}

	private var _preloaded:Bool = false;

	function _preloadPlay():Void {
		visible = true;
		resume();
		_preloaded = false;
		onStart.dispatch();
	}

	override function destroy():Void {
		if (bitmap != null) {
			bitmap.onEndReached.removeAll();
			bitmap.onFormatSetup.removeAll();
			bitmap.onPlaying.removeAll();
		}

		onReady.removeAll();
		onReady.destroy();

		onFinish.removeAll();
		onFinish.destroy();

		onStart.removeAll();
		onStart.destroy();

		_videos.remove(this);

		super.destroy();
	}
}

#else

// Stub class for unsupported platforms
class DoorsVideoSprite extends flixel.FlxSprite {
	public static function init() {}

	public static var _videos:Array<DoorsVideoSprite> = [];

	public static final LOOPING:String = ':input-repeat=65535';
	public static final MUTED:String = ':no-audio';

	public final onFinish:flixel.util.FlxSignal = new flixel.util.FlxSignal();
	public final onReady:flixel.util.FlxSignal = new flixel.util.FlxSignal();
	public final onStart:flixel.util.FlxSignal = new flixel.util.FlxSignal();

	public var bitmap:Dynamic = null;
	private var wasPlaying:Bool = false;

	public function new(x:Float = 0, y:Float = 0, destroyOnFinish:Bool = true):Void {
		super(x, y);
	}

	public function preload(path:Dynamic, ?options:Array<String>):DoorsVideoSprite {
		return this;
	}

	public function playVideo():Void {}
	public function pause():Void {}
	public function resume():Void {}

	override function destroy():Void {
		onReady.removeAll();
		onReady.destroy();
		onFinish.removeAll();
		onFinish.destroy();
		onStart.removeAll();
		onStart.destroy();
		_videos.remove(this);
		super.destroy();
	}
}
#end
