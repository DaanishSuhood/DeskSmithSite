; Shared by the three screenshot scripts: shows a window without it being seen or taking the focus, and captures it.
SetTimer(() => ExitApp(), -120000)
Out := A_ScriptDir "\..\out\"
; An error goes to the log and ends the run, never to a dialog on the user's screen.
OnError((e, *) => (FileAppend(e.Message " " e.Extra " line " e.Line " " e.Stack "`n", Out "log.txt"), ExitApp(1)))

; On screen but invisible, click-through, never activated.
Ghost(g, opts := "") {
    g.Opt("+E0x08000020")
    g.Show("Hide " opts)
    WinSetTransparent(1, g)
    g.Show("NA x60 y20")
}

Snap(g, name) {
    hwnd := g.Hwnd
    DllCall("RedrawWindow", "Ptr", hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x185)
    ; Each control by itself too: Windows can leave some of a covered window unpainted.
    for ctl in g {
        DllCall("ShowWindow", "Ptr", ctl.Hwnd, "Int", ctl.Visible ? 8 : 0)
        DllCall("RedrawWindow", "Ptr", ctl.Hwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x585)
    }
    Sleep(350)
    r := Buffer(16), f := Buffer(16)
    DllCall("GetWindowRect", "Ptr", hwnd, "Ptr", r)
    DllCall("dwmapi\DwmGetWindowAttribute", "Ptr", hwnd, "UInt", 9, "Ptr", f, "UInt", 16)
    w := NumGet(r, 8, "Int") - NumGet(r, 0, "Int"), h := NumGet(r, 12, "Int") - NumGet(r, 4, "Int")
    sdc := DllCall("GetDC", "Ptr", 0, "Ptr"), dc := DllCall("CreateCompatibleDC", "Ptr", sdc, "Ptr")
    bm := DllCall("CreateCompatibleBitmap", "Ptr", sdc, "Int", w, "Int", h, "Ptr"), DllCall("SelectObject", "Ptr", dc, "Ptr", bm)
    DllCall("PrintWindow", "Ptr", hwnd, "Ptr", dc, "UInt", 2)
    bi := Buffer(40, 0), NumPut("UInt", 40, "Int", w, "Int", -h, "UShort", 1, "UShort", 32, bi)
    px := Buffer(w * h * 4)
    DllCall("GetDIBits", "Ptr", dc, "Ptr", bm, "UInt", 0, "UInt", h, "Ptr", px, "Ptr", bi, "UInt", 0)
    o := FileOpen(Out name ".raw", "w"), o.RawWrite(px), o.Close()
    FileAppend(name " " w " " h " " (NumGet(f, 0, "Int") - NumGet(r, 0, "Int")) " " (NumGet(f, 4, "Int") - NumGet(r, 4, "Int")) " "
        . (NumGet(f, 8, "Int") - NumGet(f, 0, "Int")) " " (NumGet(f, 12, "Int") - NumGet(f, 4, "Int")) "`n", Out "sizes.txt")
    DllCall("DeleteDC", "Ptr", dc), DllCall("DeleteObject", "Ptr", bm), DllCall("ReleaseDC", "Ptr", 0, "Ptr", sdc)
}

; Stands in for Word, Excel and Outlook. Every property and method does nothing, so nothing is opened, sent or printed.
class NoOffice {
    __Get(name, params) => name = "ProtectContents" ? 0 : this
    __Set(name, params, value) => 0
    __Call(name, params) => this
}
NoCom(*) => NoOffice()

; Nothing reaches the keyboard, other programs, the user's folders or the screen.
Hotkey(*) => 0
Send(*) => 0
Run(*) => 0
WinActivate(*) => 0
DirCreate(*) => 0
MsgBox(t := "", *) => (FileAppend("MSG " t "`n", Out "log.txt"), "")
