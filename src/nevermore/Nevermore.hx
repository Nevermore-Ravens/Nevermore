package nevermore;

#if !NEVERMORE_NO_MODCHARTS
import nevermore.modchart.ModchartManager;
#end
import nevermore.backend.Git.Commit;

import nevermore.play.behaviors.*;
import nevermore.skins.*;

enum abstract ScrollDirection(String) from String to String {
	var UP = 'Up';
	var DOWN = 'Down';
	var NONE = 'None';
	//var TAIKO = 'Taiko no Tatsujin';
}

@:structInit
@:publicFields
class NevermoreSettings {
	/**
	Shifts the time of all notes forward or backward, or the playhead relative to the audio position.
	Negative values mean you have to hit notes earlier, and positive values mean you have to hit them later.
	*/
	var inputOffset:Float = 0;

	/**.  
	Shifts the visual playhead of all notes relative to the receptors, rather than the audio.
	Negative values moves the playhead to be "after" the receptors.
	*/                                     
	var visualOffset:Float = 0;

	/**
	The delay in the audio driver itself.  
	When audio is played, it doesn't play *exactly* when it should,
	resulting in it playing a couple milliseconds later.  
	This causes the time of the sound object being slightly behind
	than where the actual sound position is.  
	This variable accounts for that.
	*/

	// TODO (maybe):
	// this variable doesn't actually do shit lol
	// afaik getting audio driver offset is pretty much impossible on lime
	// if it isn't maybe try and figure it out later ? i feel like this would
	// be useful for hitsounds
	var audioOffset:Float = 0.0;

	#if !NEVERMORE_NO_QUANTIZATION
	/**
	Changes note colours to have custom luminosity.
	For quants, Nevermore uses StepMania's noteskin colours by default.
	(see core/NoteColor.hx)
	*/
	var luminize:Bool = false;
	#end

	/**
	How many times the game will compress sustain vertices.  
	Higher values will stretch the hold graphic for more performance.  
	Recommended to be at lower values if you're playing modcharts,
	but otherwise higher values for casual play.
	*/
	var holdGrain:Int = 5;

	/**
	How many times note fields will render per second.  
	Setting this to your monitor's refresh rate (or double) is recommended.
	*/
	var notefieldFramerate = 60;

	/**
	How receptors should glow whenever a sustain/tap note is hit.
	List:
	* Note - Relative to the colour that the note is.
	* Judgement - Relative to the colour of the judgement for that note.
	* Off - Disables glowing entirely.
	*/
	var receptorGlow:String = 'Note';
}

@:structInit
@:publicFields
class NevermoreInitialization {
	/**
	The judgements to use for this instance of Nevermore.
	*/
	var judgements:String = 'StepMania';

	/**
	The hit windows to use for this instance of Nevermore.
	*/
	var hitWindows:String = 'StepMania J4';

	/**
	The quantization colours to use for this instance of Nevermore.
	*/
	var quants:String = 'StepMania';

	/**
	The lane colours to use for this instance of Nevermore.
	*/
	var laneColors:String = 'Custom';

	/**
	The root asset folder to use for this instance of Nevermore.
	*/
	var assets:String = 'assets';

	/**
	Which style/shape the fallback noteskin should take.
	*/
	var noteFallbackStyle:String = 'arrow';
}

class Nevermore {
	/**
	The current version of Nevermore.
	*/
	public static final version:String = '1.0.0';

	/**
	The current modifiable settings of Nevermore.
	*/
	public static var settings:NevermoreSettings = null;
	
	/**
	Whether the game can be considered "paused".  
	Used for note field inputs.

	(why does flixel not have a variable for this)
	*/
	public static var paused(get, never):Bool;
	static function get_paused():Bool {
		return !FlxG.state.persistentUpdate && FlxG.state.subState != null;
	}

	/**
	If Nevermore was initialized or not.
	*/
	public static var initialized:Bool = false;

	/**
	The current Git commit that Nevermore is on.
	*/
	public static var commit(get, never):Commit;
	static function get_commit():Commit return Git.commit;

	/**
	The current Git branch that Nevermore is on.
	*/
	public static var branch(get, never):String;
	static function get_branch():String return Git.branch;

	/**
	Initializes Nevermore.
	@param config What type of configurations you want Nevermore to use as a default.
	Not to be confused with `NevermoreSettings`.
	*/
	public static function init(?config:NevermoreInitialization) {
		if (initialized) return;
		initialized = true;

		config ??= {};
		settings = {};

		Sys.println('Starting Nevermore...');
		Sys.println('Version: $version, commit ${commit.shortHash}');
		Sys.println('');

		Assets.init(config.assets);
		Sys.println('Linked the assets folder "${config.assets}".');

		FlxG.plugins.add(new Conductor());
		Sys.println('Started the conductor/head clock.');

		Controls.init();
		Sys.println('Initialized inputs.');

		HitWindows.type = config.hitWindows;
		Sys.println('Using "${config.hitWindows}" hit windows.');

		Judgement.reset(config.judgements);
		Sys.println('Using "${config.judgements}" judgements.');

		NoteColor.quantType = config.quants;
		Sys.println('Using "${config.quants}" quantization colors.');
		NoteColor.type = config.laneColors;
		Sys.println('Using "${config.laneColors}" lane colors.');

		NoteBehavior.register('Fake', FakeBehavior);
		NoteBehavior.register('Mine', MineBehavior);
		NoteBehavior.register('Roll', RollBehavior);
		Sys.println('Registered note behaviors: ${NoteBehavior._list}');

		Noteskin.fallbackKey = "_fallbackNoteskin/" + config.noteFallbackStyle;
		NoteskinSection.register('grid', GridSection);
		Sys.println('Using ${config.noteFallbackStyle}s for the noteskin fallback.');

		#if !NEVERMORE_NO_MODCHARTS 
		ModchartManager.setupRedirects();
		#end

		FlxG.signals.postStateSwitch.add(() -> {
			FlxG.camera.bgColor = 0x00;
			Assets.cache.clearUnused();
		});

		Sys.println('Done!');
		Sys.println('');
	}
}