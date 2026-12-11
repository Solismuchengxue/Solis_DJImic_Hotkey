#Requires AutoHotkey v2.0
#Include ..\app\ui\MediaVolumeGuard.ahk
#NoTrayIcon

Check(condition, message) {
    if !condition
        throw Error(message)
}

try {
    guard := MediaVolumeGuard(A_Args[1])
    Check(!guard.Hook, 'The media hook must be disabled initially')
    guard.Start()
    first := guard.Hook
    Check(first, 'Enabling media interception must install the native hook')
    guard.Start()
    Check(guard.Hook = first, 'Repeated start must retain the same hook')
    guard.Stop()
    guard.Stop()
    Check(!guard.Hook, 'Pause and repeated cleanup must release the hook')
    guard.Start()
    Check(guard.Hook, 'Resume must install the hook again')
    guard.Stop()

    missing := MediaVolumeGuard(A_Args[1] '.missing')
    failed := false
    try missing.Start()
    catch OSError
        failed := true
    Check(failed && !missing.Hook, 'A failed install must leave the media guard disabled')
    FileAppend 'PASS native media hook activation, pause, resume, repeated cleanup and missing component', '*'
    ExitApp 0
} catch as failure {
    FileAppend Format('FAIL at line {}: {}', failure.Line, failure.Message), '*', 'UTF-8'
    ExitApp 1
}
