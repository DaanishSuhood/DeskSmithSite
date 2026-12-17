; SheetSplit with a made-up workbook. The app's own plan, run and log are used, with Excel replaced by NoOffice.
Book := "C:\Users\John\Documents\Orders 2026.xlsx", Shot := ""
FakeTabs := []
for t in [["Orders", -1, 0, 12001], ["North", -1, 0, 3020], ["South", -1, 0, 2871], ["East", -1, 0, 3344], ["West", -1, 0, 2766], ["Sheet7", -1, 1, 0], ["Lookup", 0, 0, 40]]
    FakeTabs.Push({ idx: A_Index, name: t[1], visible: t[2], isWs: true, empty: t[3], lastRow: t[4] })
FileExist(p) => InStr(p, ".ico") || IsSet(Book) && p = Book ? "A" : ""
DirExist(*) => "D"

BuildGui()
SetSource(Book)
Snap(S.gui, "split-tabs")
Shot := "split-tabs-run", RunSplit(), Shot := "", Sleep(1500) ; until the progress bar has caught up
Snap(S.gui, "split-tabs-done")
S.pb.Value := 0, Status("Ready - Orders 2026.xlsx  (7 tabs)")
S.rbRows.Value := 1, UpdatePreview()
S.cbSeparate.Value := 1, UpdatePreview()
Snap(S.gui, "split-rows-files")
Shot := "split-rows-run", RunSplit(), Shot := "", Sleep(1500) ; until the progress bar has caught up
Snap(S.gui, "split-rows-done")
ExitApp()
