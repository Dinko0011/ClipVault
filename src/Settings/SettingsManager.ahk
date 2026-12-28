class SettingsManager {
    __New(path) {
        this.path := path

        this.values := Map(
            "CaptureText", true,
            "CaptureFiles", true,
            "PrivateMode", false,
            "StartWithWindows", false,
            "OpenHotkey", "^+v",
            "MaxEntries", 500,
            "RetentionDays", 30,
            "MaxTextLength", 100000
        )

        this.Load()
    }

    Get(key) {
        if !this.values.Has(key)
            throw Error("Unknown setting: " key)
        return this.values[key]
    }

    Set(key, value) {
        if !this.values.Has(key)
            throw Error("Unknown setting: " key)
        this.values[key] := value
    }

    Load() {
        if !FileExist(this.path)
            return

        for key, defaultValue in this.values {
            value := IniRead(this.path, "Settings", key, defaultValue)

            try {
                if key = "CaptureText" || key = "CaptureFiles" || key = "PrivateMode" || key = "StartWithWindows"
                    value := value = "1" || StrLower(value) = "true"
                else if IsInteger(defaultValue)
                    value := Integer(value)
                else
                    value := value
            } catch {
                value := defaultValue
            }

            this.values[key] := value
        }
    }

    Save() {
        SplitPath(this.path, , &directory)
        DirCreate(directory)

        for key, value in this.values
            IniWrite(value, this.path, "Settings", key)
    }
}