; CSVSweep searching the made-up files that make_csv.py writes. These are real searches.
BuildGui()
G := SB.Gui
loop Files A_ScriptDir "\..\csv\*.csv"
    CsvFiles.Push(A_LoopFileFullPath)
FileCountText.Value := CsvFiles.Length " file(s) loaded"
Snap(G, "sweep-loaded")
Search("Harbour", "a", false)
SendMessage(0x0007, 0, 0, LV) ; the grid draws its selection as if it had the focus
for n in [2, 5, 7]
    LV.Modify(n, "Select"), Snap(G, "sweep-pick" A_Index)
AddSelectedToList(), Snap(G, "sweep-added")
Search("Cartr", "b", false)
G["FuzzySearch"].Value := 1, Snap(G, "sweep-fuzzy")
DoSearch(G["BtnSearch"]), Snap(G, "sweep-b-found2")
SendMessage(0x0007, 0, 0, LV), LV.Modify(1, "Select"), LV.Modify(2, "Select"), Snap(G, "sweep-b-pick")
AddSelectedToList(), Snap(G, "sweep-b-added")
ToggleView(), Snap(G, "sweep-list")
ExitApp()

Search(term, tag, fuzzy) {
    loop StrLen(term)
        SearchEdit.Value := SubStr(term, 1, A_Index), Snap(G, "sweep-" tag "-type" A_Index)
    DoSearch(G["BtnSearch"])
    Snap(G, "sweep-" tag "-found")
}
