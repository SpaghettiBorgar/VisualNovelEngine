module util;

import std.stdio;
import std.string;
import std.datetime.systime;
import colorize;

ulong getTime()
{
	return Clock.currTime().stdTime() / 10_000;
}

enum LogLevel
{
	Default = fg.white,
	Warning = fg.yellow,
	Error = fg.red,
	Debug = fg.light_black
}

void log(T)(T msg, LogLevel level = LogLevel.Default)
{
	import std.conv : to;
	writefln("%s", color(to!string(msg), level));
}
