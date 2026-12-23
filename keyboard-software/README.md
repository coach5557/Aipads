# Keyboard software

Extras for the MKESPN mini keypad with a knob, on Windows.

## knob-macros

An AutoHotkey v2 helper that lets the knob run macros. Press the knob to switch between macros and volume.

1. In the Gaming Keyboard app, set the knob's left turn to Volume down and its right turn to Volume up, then save to the pad.
2. Run `knob-macros.ahk`.

By default the knob sends `Ctrl+Alt+Shift+Left` and `Ctrl+Alt+Shift+Right`, which `ai-pad.ahk` turns into previous and next track. Change this in `knob-macros.ini`, then reload the helper from its tray icon.

## redesign

Changed images, layout and wording for the Gaming Keyboard app. The app itself is not included, so you need it installed already.

1. Close the app and back up its folder.
2. Copy the `1` folder from `redesign` into the app's folder and replace the existing files.
