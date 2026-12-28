class FileStore {
    Write(path, content) {
        SplitPath(path, , &directory)
        DirCreate(directory)
        temporary := path ".tmp"

        try {
            if FileExist(temporary)
                FileDelete(temporary)
            FileAppend(content, temporary, "UTF-8")
            FileMove(temporary, path, 1)
        } catch Error as err {
            if FileExist(temporary)
                try FileDelete(temporary)
            throw err
        }
    }

    Read(path) {
        if !FileExist(path)
            throw Error("File not found: " path)

        return FileRead(path, "UTF-8")
    }

    Exists(path) {
        return FileExist(path) != ""
    }

    Delete(path) {
        if !FileExist(path)
            return false

        FileDelete(path)
        return true
    }

    Copy(source, destination) {
        if !FileExist(source)
            return false

        SplitPath(destination, , &directory)
        DirCreate(directory)

        FileCopy(source, destination, 1)
        return true
    }
}