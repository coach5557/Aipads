#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent
A_MaxHotkeysPerInterval := 1000    ; no warning popup when the knob is spun fast
; Runs a macro or changes the volume when the MKESPN pad's knob is turned.
; Press the knob to switch between the two.
; The knob must be set to Volume up / Volume down in the Gaming Keyboard app.
; Volume keys on every other keyboard keep changing the volume.
ini := A_ScriptDir "\knob-macros.ini"
macros := Map("Volume_Down", IniRead(ini, "Knob", "VolumeDown", ""), "Volume_Up", IniRead(ini, "Knob", "VolumeUp", ""))
padTime := -1000
macroMode := IniRead(ini, "Knob", "StartWith", "Macros") != "Volume"
ticksNeeded := IniRead(ini, "Knob", "TicksPerMacro", "2")
ticksNeeded := IsInteger(ticksNeeded) ? Max(1, Integer(ticksNeeded)) : 2
invertVolume := IniRead(ini, "Knob", "InvertVolume", "0") = "1"
A_IconTip := "Knob: " (macroMode ? "Macros" : "Volume")

; Listen to media controls (knob turns) and the pad's own signals (knob press)
for page in [0x0C, 0xFF00] {
    rid := Buffer(8 + A_PtrSize, 0)
    NumPut("UShort", page, "UShort", 1, "UInt", 0x100, "Ptr", A_ScriptHwnd, rid)
    if !DllCall("RegisterRawInputDevices", "Ptr", rid, "UInt", 1, "UInt", rid.Size)
        MsgBox("Could not listen for the knob.", "Knob macros"), ExitApp()
}
OnMessage(0xFF, OnRawInput)

OnRawInput(wParam, lParam, *) {
    global padTime
    header := 8 + 2 * A_PtrSize, size := 0
    DllCall("GetRawInputData", "Ptr", lParam, "UInt", 0x10000003, "Ptr", 0, "UInt*", &size, "UInt", header)
    data := Buffer(Max(size, header + 11), 0)
    if DllCall("GetRawInputData", "Ptr", lParam, "UInt", 0x10000003, "Ptr", data, "UInt*", &size, "UInt", header, "Int") <= 0
        return
    if !IsPad(NumGet(data, 8, "Ptr"))
        return
    ; A report starts 8 bytes after the header: 01 = knob turned, 06 60 00 = knob pressed
    report := NumGet(data, header + 8, "UChar")
    if report = 1
        padTime := A_TickCount
    else if report = 6 && NumGet(data, header + 9, "UShort") = 0x0060
        SwitchMode()
}

SwitchMode() {
    global macroMode := !macroMode
    A_IconTip := "Knob: " (macroMode ? "Macros" : "Volume")
    ToolTip A_IconTip
    SetTimer(() => ToolTip(), -1200)
}

IsPad(device) {
    static known := Map()
    if !device
        return false
    if !known.Has(device) {
        name := Buffer(1024, 0), chars := 512
        DllCall("GetRawInputDeviceInfoW", "Ptr", device, "UInt", 0x20000007, "Ptr", name, "UInt*", &chars)
        known[device] := InStr(StrGet(name, "UTF-16"), "VID_30FA&PID_2350") > 0
    }
    return known[device]
}

*Volume_Down::Turned("Volume_Down")
*Volume_Up::Turned("Volume_Up")

; Counts ticks in one direction. Turning back, or stopping for 1.5 seconds, starts the count again.
EnoughTicks(key) {
    static signals := 0, lastKey := "", lastTime := 0
    if (key != lastKey || A_TickCount - lastTime > 1500)
        signals := 0
    lastKey := key, lastTime := A_TickCount
    if (++signals < ticksNeeded * 2)    ; the pad sends two signals per tick
        return false
    signals := 0
    return true
}

; Wait a moment for the device report, then run the macro or pass the key on
Turned(key) => SetTimer(() => Act(key), -30)
Act(key) {
    fromPad := A_TickCount - padTime < 120
    if (macroMode && fromPad && macros[key] != "") {
        if !EnoughTicks(key)
            return
        SendLevel 1    ; lets your other AutoHotkey scripts react to it
        Send macros[key]
    } else {
        if (fromPad && invertVolume)
            key := key = "Volume_Up" ? "Volume_Down" : "Volume_Up"
        SendLevel 0
        Send "{Blind}{" key "}"
    }
}
