package online;

import haxe.Json;
// import flixel.addons.api.FlxGlasshat;
import lime.utils.Assets;
import flixel.util.FlxTimer;
import flixel.FlxG;
import PopUp;
import haxe.io.Bytes;

class Glasshat
{
    public static var fetchingData:Bool = false;

    public static var connectedToGame:Bool = false;
    public static var loggedIn:Bool = false;

    public static var connected(get, null):Bool;
    static function get_connected():Bool {
		return connectedToGame && loggedIn;
	}

    static var gotResponse:Bool = false;
    public static function initStuffs():String
    {
        return 'disabled';
    }

    public static function test()
    {
        //make tests if you need lmfao
    }

    public static function syncAchievements()
    {
                
    }
    

    /*public static function unlockAchievement(id:Int)
    {
        if (connected)
        {
            FlxGlasshat.addTrophy(id);
        }
    }

    public static function checkAchievement(id:Int, ?func:Map<String,String>->Void)
    {
        if (connected)
        {
            FlxGlasshat.fetchTrophy(id, function(mapThing:Map<String,String>)
            {
                if (func != null)
                    func(mapThing);
            });
        }
    }

    public static function getTimePlayed(func:Map<String,String>->Void)
    {
        if (connected)
        {
            FlxGlasshat.fetchData('Time', true, function(mapThing:Map<String,String>)
            {
                if (func != null)
                    func(mapThing);
            });
        }
    }*/

    public static function register() {}
    public static function login() {}

    public static inline function getScores(song:String, diff:Int, ?limit:Int = 100, ?offset:Int = 0, callBack:Dynamic){
        if (callBack != null) callBack('disabled');
    }

    public static function addScore(
        songname:String, diff:Int, hash:String,
        acc:Float, score:Int, misses:Int, mods:Array<Int>
        )
    {
    }
}