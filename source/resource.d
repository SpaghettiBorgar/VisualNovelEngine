module resource;

import std.path;
import std.file;
import std.string;
import std.array : array;
import derelict.sdl2.sdl;
import derelict.sdl2.image;
import util;
import character;

string[] IMAGEFORMATS = ["bmp", "gif", "jpg", "jpeg", "lbm", "pcx", "png", "pnm", "svg", "tga", "tiff", "webp", "xcf", "xpm", "xv"];

SDL_Renderer* renderer;
string[string] backgrounds;
SDL_Texture*[string] textureCache;
Character[string] characterCache;

void INIT_RESOURCE_HANDLER(SDL_Renderer* pRenderer)
{	
	renderer = pRenderer;
	
	backgrounds = listdir("data/backgrounds", IMAGEFORMATS);	
}

string[string] listdir(string path, string[] extensions = null)
{
	import std.algorithm : filter, canFind;
	import std.range : drop;
	try
	{
		auto files = dirEntries(path.asNormalizedPath.array, SpanMode.breadth).filter!(e => e.isFile).array;
		if(extensions)
			files = files.filter!(e => extensions.canFind(e.extension.drop(1).toLower)).array;
		files = files.array;
		auto pathDepth = path.pathSplitter.array.length;
		string[string] ret;
		foreach(e; files)
		{
			ret[e.stripExtension.pathSplitter.drop(pathDepth).buildPath] = e;
		}
		return ret;
	}
	catch (FileException e)
	{
		log(e, LogLevel.Error);
		return null;
	}
	
}

SDL_Texture* getTexture(string path)
{
	path = path.asNormalizedPath.array;
	if(path !in textureCache)
	{
		SDL_Surface* surface = IMG_Load(path.toStringz);
		if(!surface)
			log("Couldn't load image " ~ path, LogLevel.Error);
		SDL_Texture* texture = renderer.SDL_CreateTextureFromSurface(surface);
		textureCache[path] = texture;
		surface.SDL_FreeSurface();
	}
	return textureCache[path];
}

SDL_Texture* getBackground(string file)
{
	return getTexture(backgrounds[file]);
}

Character* getCharacter(string name, string initsprite = null)
{
	if(name !in characterCache)
	{	
		characterCache[name] = new Character(name, initsprite);
	}

	return &characterCache[name];
}