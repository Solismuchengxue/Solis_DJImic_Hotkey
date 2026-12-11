#Requires AutoHotkey v2.0

class MediaVolumeGuard {
    Hook := 0
    Module := 0

    __New(path) {
        this.Path := path
    }

    Start() {
        if this.Hook
            return
        ; Keep the DLL loaded until the desktop shell hook has been removed.
        ; Search only the absolute DLL directory and System32 for dependencies.
        module := DllCall('LoadLibraryExW', 'wstr', this.Path, 'ptr', 0, 'uint', 0x900, 'ptr')
        if !module
            throw OSError(A_LastError, -1, '无法加载媒体音量拦截组件，请确认便携包已完整解压。')
        try {
            install := DllCall('GetProcAddress', 'ptr', module, 'astr', 'InstallMediaVolumeGuard', 'ptr')
            if !install
                throw OSError()
            hook := DllCall(install, 'ptr')
            if !hook
                throw OSError(A_LastError, -1, '无法启用媒体音量加拦截。')
            this.Module := module
            this.Hook := hook
        } catch as failure {
            DllCall('FreeLibrary', 'ptr', module)
            throw failure
        }
    }

    Stop() {
        if !this.Hook
            return
        if !DllCall('UnhookWindowsHookEx', 'ptr', this.Hook) && A_LastError != 1404 ; ERROR_INVALID_HOOK_HANDLE
            throw OSError(A_LastError, -1, '无法释放媒体音量加拦截。')
        this.Hook := 0
        DllCall('FreeLibrary', 'ptr', this.Module)
        this.Module := 0
    }
}
