class Hotkeys {
    __New(windowManager) {
        this.windowManager := windowManager
        this.currentHotkey := ""
    }

    Register(key) {
        this.SetHotkey(key)
    }

    SetHotkey(key) {
        key := Trim(key)

        if key = ""
            throw Error("Hotkey cannot be empty.")

        if key = this.currentHotkey
            return
        Hotkey(key, (*) => this.windowManager.Show(), "On")
        oldHotkey := this.currentHotkey
        this.currentHotkey := key

        if oldHotkey != "" {
            try Hotkey(oldHotkey, "Off")
        }
    }

    Unregister() {
        if this.currentHotkey = ""
            return
        Hotkey(this.currentHotkey, "Off")
        this.currentHotkey := ""
    }
}