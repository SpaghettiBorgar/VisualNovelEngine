module character;

import derelict.sdl2.sdl;
import util;
import resource;

float DEFAULT_CHARACTER_HEIGHT = 0.85;

class Character
{
	string name;
	SDL_Texture*[string] sprites;
	string currentSprite;
	SDL_Rect* charBox;
	float x;
	float y;
	float s;

	this(string name, string initsprite = null)
	{
		this.name = name;
		log("instantiating " ~ name ~ " with sprite " ~ initsprite);
		auto spriteFiles = listdir("data/characters/" ~ name, IMAGEFORMATS);
		foreach(sprite; spriteFiles.byKeyValue)
		{
			sprites[sprite.key] = getTexture(sprite.value);
		}
		currentSprite = initsprite != null ? initsprite : "default";
		x = 0.5;
		y = 0.65;
		s = 1;
	}

	@property SDL_Texture* texture()
	{
		if(currentSprite in sprites)
			return sprites[currentSprite];
		else
			return null;
	}

	@property string sprite() { return currentSprite; }
	@property string sprite(string x) { return currentSprite = x; }

	void makeBox(int w, int h)
	{
		import std.math : round;
		int tw, th;
		texture.SDL_QueryTexture(null, null, &tw, &th);
		float ratio = cast(float) tw / th;
		int bh = cast(int) round(h * DEFAULT_CHARACTER_HEIGHT * s);
		int bw = cast(int) round(bh * ratio);
		charBox = new SDL_Rect(
			cast(int) round(x * w) - bw / 2,
			cast(int) round(y * h) - bh / 2,
			bw,
			bh
		);
	}
}