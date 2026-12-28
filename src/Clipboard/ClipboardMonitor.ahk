class ClipboardMonitor {
    __New(history, settings, logger) {
        this.history := history
        this.settings := settings
        this.logger := logger
        this.enabled := true

        this.callback := ObjBindMethod(this, "HandleChange")
        OnClipboardChange(this.callback)
    }

    HandleChange(type) {
        if !this.enabled || this.settings.Get("PrivateMode")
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
            if clip = ""
                return

            this.history.AddText(clip, isFile ? "Files" : "Text")
        } catch Error as err {
            this.logger.Error(err.Message)
        }
    }

    Pause() {
        this.enabled := false
    }

    Resume() {
        this.enabled := true
    }
}