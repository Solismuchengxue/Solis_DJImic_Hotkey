#define WIN32_LEAN_AND_MEAN
#include <windows.h>

extern IMAGE_DOS_HEADER __ImageBase;

static LRESULT CALLBACK MediaVolumeHook(int code, WPARAM window, LPARAM command)
{
    if (code == HSHELL_APPCOMMAND && GET_APPCOMMAND_LPARAM(command) == APPCOMMAND_VOLUME_UP)
        return 1;

    return CallNextHookEx(NULL, code, window, command);
}

__declspec(dllexport) HHOOK WINAPI InstallMediaVolumeGuard(void)
{
    return SetWindowsHookExW(WH_SHELL, MediaVolumeHook, (HINSTANCE)&__ImageBase, 0);
}
