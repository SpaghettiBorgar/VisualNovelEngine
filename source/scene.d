module scene;

import std.stdio;
import std.format;
import std.string;
import std.conv;
import std.file;
import std.container.array;
import std.typecons : Tuple, tuple;
import std.process : environment;
import derelict.sdl2.sdl;
import util;
import resource;
import text;
import character;

class FileException : Exception
{
	this(string file = __FILE__, size_t line = __LINE__) nothrow @nogc
	{
		super("Error opening file", file, line);
	}
}

class Scene
{
	SDL_Renderer* renderer;
	File file;
	string[] instructions;
	int curInstruction;
	string currentText;
	string currentSpeaking;
	SDL_Texture* background;
	SDL_Texture* currentTextTexture;
	SDL_Texture* currentSpeakingTexture;
	SDL_Texture*[] promptOptionTextures;
	SDL_Rect* textBox;
	SDL_Rect* personTextBox;
	SDL_Rect* promptOptionBox;
	SDL_Rect*[] promptOptionBoxes;
	Character*[] currentCharacters;
	Branch[] branches;

	this(SDL_Renderer* renderer, int sceneID)
	{
		this.renderer = renderer;
		this.file = File(sceneID.format!"data/scenes/%s/scene.sp");
		if(file.error)
			throw new FileException();
		updateMetrics();
		instructions = [""];
		while(!file.eof)
			instructions ~= file.readln().strip();
		log("scene.sp loaded successfully", LogLevel.Debug);
		log(instructions);
		next();
	}

	void next()
	{
		loop:
		while(true)
		{
			curInstruction++;
			if (curInstruction == instructions.length)
			{
				log("Scene " ~ file.name ~ " ended");
				return;
			}
			auto line = instructions[curInstruction];
			log(line, LogLevel.Debug);
			if(line.length == 0)
				continue;

			switch(line[0])
			{
			case '#':
				auto splits = line.chompPrefix("#").split;
				switch(splits[0])
				{
				case "bg":
					auto bg = splits[1];
					changeBackground(bg);
					break;
				case "ch":
					currentCharacters = [];
					foreach(newchar; splits[1 .. $])
					{
						auto parsedChar = parseCharacter(newchar);
						log("adding character " ~ parsedChar[0]);
						currentCharacters ~= getCharacter(parsedChar[0], parsedChar[1]);
					}
					updateMetrics();
					break;
				case "cm":
					foreach(newchar; splits[1 .. $])
					{
						auto parsedChar = parseCharacter(newchar);
						log("modifying character " ~ parsedChar[0]);
						foreach(c; currentCharacters)
						{
							if(c.name == parsedChar[0])
							{
								c.sprite = parsedChar[1];
							}
						}
					}
					updateMetrics();
					break;
				case "pr":
					branches ~= new Prompt(curInstruction);
					makePromptBoxes();
					break;
				default:
					log("unrecognized instruction " ~ splits[0], LogLevel.Warning);
				}
				break;
			case '-':
				string text = line[line.indexOf('"') + 1 .. line.lastIndexOf('"')];
				think(parseText(text));
				break loop;
			case ':':
				string text = line[line.indexOf('"') + 1 .. line.lastIndexOf('"')];
				say(parseText(text));
				break loop;
			default:
				if(line[0] == '<' || line[0] == '>')
					break;
				string person = line[0 .. line.indexOf(':')];
				string text = line[line.indexOf('"') + 1 .. line.lastIndexOf('"')];
				say(parseText(text), person);
				break loop;
			}
		}
	}

	void draw()
	{
		renderer.SDL_RenderCopy(background, null, null);

		foreach(c; currentCharacters)
		{
			renderer.SDL_RenderCopy(c.texture, null, c.charBox);
		}

		if(currentText && currentText != "")
		{
			renderer.SDL_SetRenderDrawColor(0, 0, 0, 150);
			renderer.SDL_RenderFillRect(textBox);
			renderer.SDL_RenderCopy(currentTextTexture, null, textBox);
			if(currentSpeaking)
			{
				renderer.SDL_RenderFillRect(personTextBox);
				renderer.SDL_RenderCopy(currentSpeakingTexture, null, personTextBox);
			}
		}
		
		foreach(i, e; promptOptionBoxes)
		{
			renderer.SDL_SetRenderDrawColor(0, 0, 0, 150);
			renderer.SDL_RenderFillRect(e);
			renderer.SDL_RenderCopy(promptOptionTextures[i], null, e);
		}
		
	}

	string parseText(string txt)
	{
		import std.array : replace;
		return txt.replace("\\ ", "\n");
	}

	Tuple!(string, string) parseCharacter(string txt)
	{
		log(txt);
		auto charsplit = txt.split(":");
		string name = charsplit[0];
		string sprite;
		if(charsplit.length > 1)
			sprite = charsplit[1];
		return tuple(name, sprite);
	}

	void think(string txt)
	{
		log("think: " ~ txt);
		currentText = txt;
		currentSpeaking = null;
		makeTextures();
	}

	void say(string txt, string person = environment.get("USER"))
	{
		txt = "「" ~ txt ~ "」";
		log("(say) " ~ person ~ ": " ~ txt);
		currentSpeaking = person;
		currentText = txt;
		makeTextures();
	}

	void changeBackground(string bg)
	{
		log("change background to: " ~ bg);
		background = getBackground(bg);
	}
	
	void makePromptBoxes()
	{
		for(int i = 0; i < (cast(Prompt) branches[$ - 1]).options.length; i++)
		{
			promptOptionBoxes ~= new SDL_Rect(
				promptOptionBox.x,
				promptOptionBox.y + promptOptionBox.h * 2 * i,
				promptOptionBox.w,
				promptOptionBox.h);
		}
		makeTextures();
	}

	void updateMetrics()
	{
		int w, h;
		renderer.SDL_GetRendererOutputSize(&w, &h);
		textBox = makeMetric(w, h, 0.15, 0.8, 0.7, 0.2);
		personTextBox = makeMetric(w, h, 0.15, 0.725, 0.1, 0.075, 0, 0, 100, 0);
		promptOptionBox = makeMetric(w, h, 0.2, 0.1, 0.6, 0.15);
		setFontSize(textBox.h / 4);
		makeTextures();
		foreach(c; currentCharacters)
			c.makeBox(w, h);
	}

	void makeTextures()
	{
		if(currentSpeaking)
			currentSpeakingTexture = renderText(currentSpeaking, personTextBox);
		currentTextTexture = renderText(currentText, textBox);
		promptOptionTextures = [];
		if(typeid(branches[$ - 1]) == typeid(Branch))
		{
			currentTextTexture = renderText((cast(Prompt)branches[$ - 1]).title, textBox);
			foreach(i, e; promptOptionBoxes)
			{
				promptOptionTextures ~= renderText((cast(Prompt)branches[$ - 1]).options[i].label, e);
			}
			
		}
	}

	SDL_Rect* makeMetric(int rw, int rh, float x, float y, float w, float h, int ox = 0, int oy = 0, int ow = 0, int oh = 0)
	{
		import std.math : round;
		return new SDL_Rect(
			cast(int) round(x * rw) + ox,
			cast(int) round(y * rh) + oy,
			cast(int) round(w * rw) + ow,
			cast(int) round(h * rh) + oh,
		);
	}
	abstract class Branch
	{
		int startLine;
		int endLine;
	}
	
	class Prompt : Branch
	{
		string title;
		Tuple!(string, "label", int, "line")[] options;
		this(int startLine)
		{
			this.startLine = startLine;
			this.title = instructions[startLine][instructions[startLine].indexOf('"') + 1 .. instructions[startLine].lastIndexOf('"')];
			int i = startLine;
			int layer;
			while(true)
			{
				i++;
				switch(instructions[i][0])
				{
				case '#':
					if(instructions[i][1..2] == "pr" || instructions[i][1..2] == "if")
						layer++;
					break;
				case '>':
					if(layer == 0)
						options ~= tuple!("label", "line")(instructions[i][instructions[i].indexOf('"') + 1 .. instructions[i].lastIndexOf('"')], i);
					break;
				case '<':
					layer--;
					if(layer < 0)
					{
						endLine = i;
						return;
					}
					break;
				default:
				}
			}
		}
	}
	
	class ConditionalBranch : Branch
	{	
		string condition;
	}

}

