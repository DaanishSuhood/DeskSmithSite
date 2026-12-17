; MergeTool with made-up members. The app's own merge loops run, with Word and Outlook replaced by NoOffice.
Docs := "C:\Users\John\Documents\", Rec := 1, Shot := ""
Members := []
for n in ["John Carter", "Maria Lopez", "Ahmed Khan", "Emma Wilson", "Wei Chen", "Grace Okafor"]
    Members.Push(Map("Name", n, "Email", StrLower(StrSplit(n, " ")[1]) "@example.com", "Subject", "Your renewal, " StrSplit(n, " ")[1], "Statement", ""))

CreateGUI()
TemplatePathEdit.Value := Docs "Renewal letter.docx", DataSourcePathEdit.Value := Docs "Members.xlsx"
OutputFolderEdit.Value := Docs "Renewals", FilenamePrefixEdit.Value := "Renewal - "
PrinterDropdown.Delete(), PrinterDropdown.Add(["Office printer"]), PrinterDropdown.Choose(1)
MergeTypeDocuments.Value := 1, SwitchMergeType("documents"), UpdateStatus("Ready", "normal", 0)
FieldNames := ["Name", "Email", "Subject", "Renews on", "Fee", "Statement"]
PopulateFieldDropdowns()
; The same two lines LoadFields ends with.
UpdateStatus("Loaded " . FieldNames.Length . " fields, " . Members.Length . " records", "success", 100)
UpdateDetailedProgress("Fields: " . JoinArray(FieldNames, ", "))
Snap(MainGui, "merge-loaded")
IsProcessing := true, SetControlsEnabled(false), Shot := "merge-pdf"
r := MergeToDocuments({ recordCount: Members.Length, doc: "", wordApp: "" }, { outputFolder: Docs "Renewals", filenameField: "Name", prefix: "Renewal - " })
IsProcessing := false, SetControlsEnabled(true)
UpdateStatus("Merge complete: " . r.success . " succeeded, " . r.failed . " failed", "success", 100)
UpdateDetailedProgress("Output folder: " . r.outputFolder)
Snap(MainGui, "merge-pdf-done")

MergeTypeEmail.Value := 1, SwitchMergeType("email")
SendFromAccountDropdown.Choose(1), EmailFieldDropdown.Choose("Email"), SubjectFieldDropdown.Choose("Subject"), AttachmentField1DD.Choose("Statement")
CommonAttachmentEdit.Value := Docs "Club calendar 2027.pdf"
UpdateStatus("Loaded " . FieldNames.Length . " fields, " . Members.Length . " records", "success", 0)
UpdateDetailedProgress("Fields: " . JoinArray(FieldNames, ", "))
Snap(MainGui, "merge-email")
IsProcessing := true, SetControlsEnabled(false), Shot := "merge-mail"
r := MergeToEmailDirect({ recordCount: Members.Length, doc: "", wordApp: "" }, { emailField: "Email", subjectField: "Subject", delaySeconds: 0 })
IsProcessing := false, SetControlsEnabled(true)
UpdateStatus("Email merge complete: " . r.success . " sent, " . r.failed . " failed", "success", 100)
UpdateDetailedProgress("Emails have been placed in your Outlook Outbox")
Snap(MainGui, "merge-mail-done")
FileAppend("merge: " r.success " ok, " r.failed " failed`n", Out "log.txt")
ExitApp()
