# AI Magic Pad

Turns a 12-key mini keypad into shortcuts for a local AI: highlight text, tap a key.

Built with AutoHotkey v2 and [Ollama](https://ollama.com) on Windows.

## Keys

Each keypad key is set to send `Ctrl+Alt+Shift` plus the character below.

| Key | What it does |
|-----|--------------|
| 1 | Fix grammar in the highlighted text |
| 2 | Explain the highlighted text, using only what it says (English or Thai) |
| 4 | Rewrite the highlighted rough prompt into a clearer one |
| 6 | Stop or start Spotify with a volume fade |
| 7 | Stop or start YouTube (any video or audio in Brave) with a volume fade |
| 3, 5, 8, 9 | Free (they only beep) |
| 0 | Panic: hide and mute |
| . | Switch between the 14B and 7B models |
| Enter | Lock or unlock keys 1-9 and "." (set this key to send Scroll Lock) |

A low beep means locked, a high beep means unlocked. `0` works either way.

## Setup

1. Install [AutoHotkey v2](https://www.autohotkey.com) and Ollama.
2. Pull the models:

       ollama pull qwen2.5:14b
       ollama pull qwen2.5:7b

3. In your keypad's software, assign the keys as in the table.
4. Run `ai-pad.ahk`.

To start it when you sign in to Windows, run `start-with-windows.ps1` once. It expects AutoHotkey in its default folder.

## Note for games

The script and keypad macros are automation. Some anti-cheat systems do not allow that, so check your game's rules, or close the script while you play.
