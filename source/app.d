import std.stdio;
import std.conv;
import std.string;
import derelict.sdl2.sdl;
import derelict.sdl2.image;
import derelict.sdl2.ttf;
import util;
import scene;
import resource;
import text;

class SDLException : Exception
{
	this(string file = __FILE__, size_t line = __LINE__) nothrow @nogc
	{
		super(cast(string) SDL_GetError().fromStringz, file, line);
	}
}

SDL_Window* window;
SDL_Renderer* renderer;
bool quit;
SDL_Texture* test;
Scene currentScene;

void main()
{
	DerelictSDL2.load();
	DerelictSDL2Image.load();
	DerelictSDL2ttf.load();
	
	if(SDL_Init(SDL_INIT_EVERYTHING) < 0)
		throw new SDLException();

	if(TTF_Init() < 0)
		throw new SDLException();

	window = SDL_CreateWindow("SDL App", SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED, 800, 600, SDL_WINDOW_SHOWN | SDL_WINDOW_RESIZABLE);
	if(!window)
		throw new SDLException();

	SDL_SetHint(SDL_HINT_RENDER_VSYNC, "1");
	SDL_SetHint(SDL_HINT_RENDER_SCALE_QUALITY, "2");
	renderer = SDL_CreateRenderer(window, -1, SDL_RENDERER_ACCELERATED);
	if(!renderer)
		throw new SDLException();
	renderer.SDL_SetRenderDrawBlendMode(SDL_BLENDMODE_BLEND);

	INIT_RESOURCE_HANDLER(renderer);
	INIT_TEXT_RENDER(renderer);

	while(!quit)
	{
		poll();
		update();
		draw();
	}

	SDL_DestroyRenderer(renderer);
	SDL_DestroyWindow(window);

	SDL_Quit();
}

void poll()
{
	SDL_Event event;
	while(SDL_PollEvent(&event))
	{
		switch(event.type)
		{
		case SDL_QUIT:
			quit = true;
			break;
		case SDL_MOUSEMOTION:
			onMouseMotion(event.motion);
			break;
		case SDL_MOUSEBUTTONDOWN:
			onMouseDown(event.button);
			break;
		case SDL_MOUSEBUTTONUP:
			onMouseUp(event.button);
			break;
		case SDL_MOUSEWHEEL:
			onMouseWheel(event.wheel);
			break;
		case SDL_KEYDOWN:
			onKeyDown(event.key);
			break;
		case SDL_KEYUP:
			onKeyUp(event.key);
			break;
		case SDL_DROPFILE:
			onFileDrop(event.drop);
			break;
		case SDL_WINDOWEVENT:
			onWindowEvent(event.window);
			break;
		case SDL_TEXTINPUT:
			break;
		default:
			log("Unhandled event of type " ~ format("0x%X", event.type), LogLevel.Warning);
		}
	}
}

void update()
{
	if(!currentScene)
	{
		log("Loading scene 1");
		currentScene = new Scene(renderer, 1);
	}
}

void draw()
{
	renderer.SDL_RenderClear();
	
	currentScene.draw();

	renderer.SDL_RenderPresent();
}

void onMouseMotion(SDL_MouseMotionEvent event)
{

}

void onMouseDown(SDL_MouseButtonEvent event)
{

}

void onMouseUp(SDL_MouseButtonEvent event)
{

}

void onMouseWheel(SDL_MouseWheelEvent event)
{

}

void onKeyDown(SDL_KeyboardEvent event)
{
	switch(event.keysym.sym)
	{
	case SDLK_SPACE:
		currentScene.next();
		break;
	default:
	}
}

void onKeyUp(SDL_KeyboardEvent event)
{

}

void onFileDrop(SDL_DropEvent event)
{

}

void onWindowEvent(SDL_WindowEvent event)
{
	switch(event.event)
	{
	case SDL_WINDOWEVENT_RESIZED:
		currentScene.updateMetrics();
		break;
	default:
	}
}