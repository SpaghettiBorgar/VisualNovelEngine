module text;

import std.string;
import std.conv;
import std.utf;
import derelict.sdl2.sdl;
import derelict.sdl2.ttf;
import util;

SDL_Renderer* renderer;
TTF_Font* font;
SDL_Color color;

void INIT_TEXT_RENDER(SDL_Renderer* pRenderer)
{
	renderer = pRenderer;
	font = TTF_OpenFont("data/fonts/Vera.ttf", 24);
	color = SDL_Color(255, 255, 255, 255);
}

SDL_Texture* renderText(string txt, SDL_Rect* bounds)
{
	if(txt == null || txt == "")
		return null;
	SDL_Surface* textSurface = TTF_RenderUNICODE_Blended_Wrapped(font, cast(ushort*) txt.toUTF16z, color, bounds.w);
	if(!textSurface)
	{
		log(TTF_GetError().to!string, LogLevel.Error);
		return null;
	}
	SDL_PixelFormat* fmt = textSurface.format;
	SDL_Surface* surface = SDL_CreateRGBSurface(0, bounds.w, bounds.h, fmt.BitsPerPixel, fmt.Rmask, fmt.Gmask, fmt.Bmask, fmt.Amask);
	textSurface.SDL_BlitSurface(null, surface, new SDL_Rect(0, 0, textSurface.w, textSurface.h));
	SDL_Texture* texture = renderer.SDL_CreateTextureFromSurface(surface);
	textSurface.SDL_FreeSurface();
	surface.SDL_FreeSurface();
	return texture;
}

void setFontSize(int x)
{
	font = TTF_OpenFont("data/fonts/Vera.ttf", x);
}