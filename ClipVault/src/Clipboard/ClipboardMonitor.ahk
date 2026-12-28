class ClipboardMonitor {
    __New(history, settings, logger) {
        this.history := history
        this.settings := settings
        this.logger := logger
        this.enabled := true

        OnClipboardChange(ObjBindMethod(this, "HandleChange"))
    }

    HandleChange(type) {
        if !this.enabled || this.settings.Get("PrivateMode")
            return

        try {
            if type = 1 {
                if !this.settings.Get("CaptureText")
                    return

                clip := A_Clipboard
                if clip != ""
                    this.history.AddText(clip, "Text")
            }
            else if type = 2 {
                if !this.settings.Get("CaptureFiles")
                    return

                clip := A_Clipboard
                if clip != ""
                    this.history.AddText(clip, "Files")
            }
        }
        catch Error as err {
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