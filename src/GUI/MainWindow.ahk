class MainWindow {
    __New(app) {
        this.app := app
        this.visibleEntries := []
        this.selectedId := ""
        this.gui := Gui("+Resize +MinSize700x440", "ClipVault")
        this.gui.SetFont("s9", "Segoe UI")
        this.gui.BackColor := "F3F3F3"
        this.search := this.gui.AddEdit("x12 y12 w440 h26")
        this.search.SetFont("s10", "Segoe UI")
        this.search.OnEvent("Change", (*) => this.Refresh())
        this.filter := this.gui.AddDropDownList("x462 y12 w130 Choose1", ["All", "Pinned", "Text", "Files"])
        this.filter.OnEvent("Change", (*) => this.Refresh())
        this.pinButton := this.gui.AddButton("x602 y11 w78 h27", "Pin")
        this.pinButton.OnEvent("Click", (*) => this.TogglePin())
        this.list := this.gui.AddListView("x12 y50 w668 h250 -Multi Grid", ["Type", "Content", "Copied", "Pinned"])
        this.list.ModifyCol(1, 65)
        this.list.ModifyCol(2, 360)
        this.list.ModifyCol(3, 150)
        this.list.ModifyCol(4, 55)
        this.list.OnEvent("ItemSelect", ObjBindMethod(this, "OnSelect"))
        this.list.OnEvent("DoubleClick", (*) => this.CopySelected())
        this.previewLabel := this.gui.AddText("x12 y312 w650 h20", "Preview")
        this.preview := this.gui.AddEdit("x12 y334 w668 h90 ReadOnly -Wrap")
        this.copyButton := this.gui.AddButton("x12 y434 w90 h28", "Copy")
        this.deleteButton := this.gui.AddButton("x110 y434 w90 h28", "Delete")
        this.clearButton := this.gui.AddButton("x208 y434 w120 h28", "Clear unpinned")
        this.settingsButton := this.gui.AddButton("x590 y434 w90 h28", "Settings")
        this.status := this.gui.AddText("x12 y470 w668 h20")
        this.copyButton.OnEvent("Click", (*) => this.CopySelected())
        this.deleteButton.OnEvent("Click", (*) => this.DeleteSelected())
        this.clearButton.OnEvent("Click", (*) => this.ClearUnpinned())
        this.settingsButton.OnEvent("Click", (*) => this.app.ShowSettings())
        this.gui.OnEvent("Size", ObjBindMethod(this, "OnSize"))
        this.gui.OnEvent("Close", ObjBindMethod(this, "OnClose"))
        this.Refresh()
    }

    Show() {
        this.gui.Show("w700 h505")
        this.search.Focus()
        this.Refresh()
    }

    Hide() => this.gui.Hide()

    OnClose(*) {
        this.Hide()
        return 1
    }

    OnSize(guiObj, minMax, width, height) {
        if minMax = -1
            return

        listHeight := Max(150, height - 255)
        this.search.Move(, , Max(200, width - 260))
        this.filter.Move(Max(220, width - 228))
        this.pinButton.Move(Max(330, width - 88))
        this.list.Move(, , Max(300, width - 24), listHeight)
        previewY := 62 + listHeight
        this.previewLabel.Move(, previewY)
        this.preview.Move(, previewY + 22, Max(300, width - 24), 90)
        buttonY := height - 71
        this.copyButton.Move(, buttonY)
        this.deleteButton.Move(, buttonY)
        this.clearButton.Move(, buttonY)
        this.settingsButton.Move(width - 110, buttonY)
        this.status.Move(, height - 34, width - 24)
    }

    Refresh() {
        selectedId := this.selectedId
        this.visibleEntries := this.app.history.GetEntries(this.search.Value, this.filter.Text)
        this.list.Delete()
        selectedRow := 0

        for index, entry in this.visibleEntries {
            copied := FormatTime(entry["created"], "yyyy-MM-dd HH:mm")
            this.list.Add(, entry["type"], entry["title"], copied, entry["pinned"] ? "Yes" : "")
            if entry["id"] = selectedId
                selectedRow := index
        }

        monitoring := this.app.IsMonitoring() ? "Monitoring active" : "Monitoring paused/private"
        this.status.Text := this.visibleEntries.Length " items shown    |    " monitoring

        if selectedRow {
            this.list.Modify(selectedRow, "Select Focus")
            this.OnSelect(this.list, selectedRow, true)
        } else {
            this.selectedId := ""
            this.pinButton.Text := "Pin"
            this.preview.Value := this.visibleEntries.Length ? "Select an item to preview its contents." : "No matching items."
        }
    }

    OnSelect(guiObj, row, selected) {
        if !selected || row < 1 || row > this.visibleEntries.Length
            return

        entry := this.visibleEntries[row]
        this.selectedId := entry["id"]
        this.preview.Value := entry["content"]
        this.pinButton.Text := entry["pinned"] ? "Unpin" : "Pin"
    }

    GetSelected() {
        if this.selectedId = ""
            return false
        return this.app.history.Find(this.selectedId)
    }

    CopySelected() {
        entry := this.GetSelected()
        if !IsObject(entry)
            return

        A_Clipboard := entry["content"]
        this.status.Text := "Copied to clipboard."
    }

    TogglePin() {
        entry := this.GetSelected()
        if !IsObject(entry)
            return

        try {
            this.app.history.TogglePin(entry["id"])
            this.Refresh()
        } catch Error as err {
            MsgBox(err.Message, "ClipVault", "Icon!")
        }
    }

    DeleteSelected() {
        entry := this.GetSelected()
        if !IsObject(entry)
            return

        try {
            if !this.app.history.Delete(entry["id"]) {
                MsgBox("Unpin this item before deleting it.", "ClipVault", "Iconi")
                return
            }
            this.Refresh()
        } catch Error as err {
            MsgBox(err.Message, "ClipVault", "Icon!")
        }
    }

    ClearUnpinned() {
        answer := MsgBox("Delete all unpinned clipboard entries?", "ClipVault", "YesNo Icon!")
        if answer = "Yes" {
            try {
                this.app.history.ClearUnpinned()
                this.Refresh()
            } catch Error as err {
                MsgBox(err.Message, "ClipVault", "Icon!")
            }
        }
    }
}