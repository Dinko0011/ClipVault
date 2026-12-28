
class Application {
    __New() {
        this.dataDir := EnvGet("LOCALAPPDATA") "\ClipVault"
        DirCreate(this.dataDir)

        this.settings := SettingsManager(this.dataDir "\settings.ini")
        this.history := HistoryManager(this.dataDir, this.settings, ObjBindMethod(this, "Log"))

        this.monitoring := true
        this.hotkey := this.settings.Get("OpenHotkey")
        this.settingsWindow := false
        this.window := MainWindow(this)
    }

    Start() {
        Hotkey(this.hotkey, (*) => this.window.Show())
        OnClipboardChange(ObjBindMethod(this, "ClipboardChanged"))
        OnExit(ObjBindMethod(this, "OnExit"))

        tray := A_TrayMenu
        tray.Delete()
        tray.Add("Open ClipVault", (*) => this.window.Show())
        tray.Add("Pause monitoring", (*) => this.ToggleMonitoring())
        tray.Add("Private mode", (*) => this.TogglePrivateMode())
        tray.Add()
        tray.Add("Settings", (*) => this.ShowSettings())
        tray.Add("Exit", (*) => ExitApp())

        tray.Default := "Open ClipVault"
        tray.ClickCount := 2

        A_IconTip := "ClipVault"
        this.Log("INFO", "Started")
    }

    IsMonitoring() {
        return this.monitoring && !this.settings.Get("PrivateMode")
    }

    ClipboardChanged(type) {
        if !this.IsMonitoring()
            return

        try {
            isFile := DllCall("IsClipboardFormatAvailable", "UInt", 15, "Int")

            if isFile {
                if !this.settings.Get("CaptureFiles")
                    return
            } else {
                if type != 1 || !this.settings.Get("CaptureText")
                    return
            }

            clip := A_Clipboard
            if !clip
                return

            this.history.AddText(clip, isFile ? "Files" : "Text")
        } catch Error as err {
            this.Log("ERROR", err.Message)
        }
    }

    ToggleMonitoring() {
        this.monitoring := !this.monitoring

        this.window.Refresh()
    }

    TogglePrivateMode() {
        private := this.settings.Get("PrivateMode")
        this.settings.Set("PrivateMode", !private)

        this.window.Refresh()
    }

    ShowSettings() {
        if this.settingsWindow {
            this.settingsWindow.Show()
            return
        }

        win := Gui("+Owner" this.window.gui.Hwnd, "ClipVault Settings")
        win.SetFont("s9", "Segoe UI")

        text := win.AddCheckBox("x16 y16 w300", "Capture text")
        text.Value := this.settings.Get("CaptureText")

        files := win.AddCheckBox("x16 y42 w300", "Capture file lists")
        files.Value := this.settings.Get("CaptureFiles")

        private := win.AddCheckBox("x16 y68 w300", "Private mode")
        private.Value := this.settings.Get("PrivateMode")

        startup := win.AddCheckBox("x16 y94 w300", "Start with Windows")
        startup.Value := this.settings.Get("StartWithWindows")

        win.AddText("x16 y134 w140", "Maximum entries")
        win.AddEdit("x164 y130 w100 vMaxEntries", this.settings.Get("MaxEntries"))

        win.AddText("x16 y166 w145", "Retention (days, 0 = off)")
        win.AddEdit("x164 y162 w100 vRetentionDays", this.settings.Get("RetentionDays"))

        win.AddText("x16 y198 w140", "Open shortcut")
        win.AddEdit("x164 y194 w150 vOpenHotkey", this.hotkey)

        save := win.AddButton("x16 y236 w90", "Save")
        cancel := win.AddButton("x116 y236 w90", "Cancel")

        save.OnEvent("Click", (*) => this.SaveSettings(win, text, files, private, startup))
        cancel.OnEvent("Click", (*) => this.CloseSettings())
        win.OnEvent("Close", (*) => this.CloseSettings())

        this.settingsWindow := win
        win.Show("w340 h282")
    }

    CloseSettings() {
        if !this.settingsWindow
            return 1

        this.settingsWindow.Destroy()
        this.settingsWindow := false

        return 1
    }

    SaveSettings(win, text, files, private, startup) {
        try {
            values := win.Submit(false)

            limit := Integer(values.MaxEntries)
            days := Integer(values.RetentionDays)
            key := Trim(values.OpenHotkey)

            if limit < 1 || limit > 50000
                throw Error("Enter a limit between 1 and 50000.")

            if days < 0 || days > 3650
                throw Error("Enter a retention period between 0 and 3650 days.")

            if key = ""
                throw Error("Enter a shortcut to open ClipVault.")

            if key != this.hotkey {
                Hotkey(key, (*) => this.window.Show())
                Hotkey(this.hotkey, "Off")
                this.hotkey := key
            }

            this.settings.Set("OpenHotkey", key)
            this.settings.Set("MaxEntries", limit)
            this.settings.Set("RetentionDays", days)
            this.settings.Set("CaptureText", text.Value)
            this.settings.Set("CaptureFiles", files.Value)
            this.settings.Set("PrivateMode", private.Value)
            this.settings.Set("StartWithWindows", startup.Value)

            this.SetStartup(startup.Value)

            this.history.CleanupExpired()
            this.history.EnforceLimit()
            this.window.Refresh()

            this.CloseSettings()
        } catch Error as err {
            MsgBox(err.Message, "ClipVault Settings", "Icon!")
        }
    }

    SetStartup(enabled) {
        key := "HKCU\Software\Microsoft\Windows\CurrentVersion\Run"

        if enabled {
            command := '"' A_AhkPath '" "' A_ScriptFullPath '"'
            RegWrite(command, "REG_SZ", key, "ClipVault")
        } else {
            try RegDelete(key, "ClipVault")
        }
    }

    Log(level, message) {
        dir := this.dataDir "\logs"
        DirCreate(dir)

        time := FormatTime(, "yyyy-MM-dd HH:mm:ss")
        try FileAppend(time " [" level "] " message "`n", dir "\ClipVault.log", "UTF-8")
    }

    OnExit(reason, *) {
        this.settings.Save()
        this.Log("INFO", "Stopped: " reason)
    }
}