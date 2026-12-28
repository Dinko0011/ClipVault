class StartupManager {
    __New() {
        this.registryKey := "HKCU\Software\Microsoft\Windows\CurrentVersion\Run"
        this.appName := "ClipVault"
        this.command := '"' A_AhkPath '" "' A_ScriptFullPath '"'
    }

    Enable() {
        RegWrite(this.command, "REG_SZ", this.registryKey, this.appName)
    }

    Disable() {
        try RegDelete(this.registryKey, this.appName)
    }

    IsEnabled() {
        try {
            command := RegRead(this.registryKey, this.appName)
            return StrLower(command) = StrLower(this.command)
        }
        return false
    }

    SetEnabled(enabled) {
        if enabled
            this.Enable()
        else
            this.Disable()
    }
}