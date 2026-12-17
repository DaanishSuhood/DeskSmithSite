# Turns scratch COPIES of the three apps into ones that only take screenshots: python -I patch.py <folder with the copies>.
# It stops if any way to reach Word, Excel or Outlook is left. See CLAUDE.md.
import pathlib, re, sys

folder = pathlib.Path(sys.argv[1])
def patch(app, start, pairs):
    path = folder / f"{app}.ahk"
    text = path.read_text(encoding="utf-8-sig").replace("\r\n", "\n")
    for a, b in [("#Requires AutoHotkey v2.0\n", "#Requires AutoHotkey v2.0\n#NoTrayIcon\n#Warn All, StdOut\n#Warn Unreachable, Off\n#Warn LocalSameAsGlobal, Off\n#Include common.ahk\n")] + start + pairs:
        assert text.count(a) == 1, (app, a, text.count(a))
        text = text.replace(a, b)
    text = re.sub(r"\bComObj(ect|Active|Get|Create)\(", "NoCom(", text)
    assert not re.search(r"\bComObj|\bComCall|\bUpdCheck\(false\)\n(?!\s*})", text.split("; Updates\n")[0]), app
    path.write_text(text, encoding="utf-8-sig")

def stub(name, args, body):  # an app function that now does something else
    return (f"\n{name}({args}) {{\n", f"\n{name}({args}) {{\n    {body}\n")

patch("MergeTool", [("CreateGUI()\nLoadPreferences()\nEnumeratePrinters()\nEnumerateOutlookAccounts()\nUpdCheck(false)\n", "#Include merge.ahk\n")], [
    ('MainGui.Show("w800 h598")', 'Ghost(MainGui, "w800 h598")'),
    ('MainGui.Show("w800 h" . (panelBottom + 128))', 'Ghost(MainGui, "w800 h" . (panelBottom + 128))'),
    stub("SavePreference", "key, value", "return"),
    stub("SetActiveRecord", "doc, recordIndex", "global Rec := recordIndex\n    return"),
    stub("GetFieldValue", "doc, fieldName", "return Members[Rec][fieldName]"),
    stub("MergeRecordToDocument", "wordApp, templateDoc, recordIndex, outputPath", "return Snap(MainGui, Shot recordIndex)"),
    stub("MergeRecordToHTML", "wordApp, templateDoc, recordIndex", 'Snap(MainGui, Shot recordIndex)\n    return ""'),
])
patch("SheetSplit", [("BuildGui()\nOnExit(QuitOnExit)\nif (A_Args.Length)\n    SetSource(A_Args[1])\nUpdCheck(false)\n", "#Include split.ahk\n")], [
    ('g.Show("w600 h620")', 'Ghost(g, "w600 h620")'),
    stub("ReadTabs", "path", "return FakeTabs"),
    stub("SnapshotTabs", "wb", "return FakeTabs"),
    ("    S.pb.Value := Round(i / total * 100)\n", "    S.pb.Value := Round(i / total * 100)\n    Snap(S.gui, Shot i)\n"),
])
patch("CSVSweep", [("BuildGui()\nLoadListFromDisk()\nUpdateListCountText()\nUpdCheck(false)\n", "#Include sweep.ahk\n")], [
    ('mainGui.Show("w900 h620")', 'Ghost(mainGui, "w900 h620")'),
    stub("SaveListToDisk", "", "return"),
])
