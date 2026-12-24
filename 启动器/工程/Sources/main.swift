import AppKit
import Darwin

let application=NSApplication.shared
let launcher=Launcher()
var single:Int32 = -1
if launcher.test {
    application.setActivationPolicy(.prohibited)
} else {
    // Reuse the predecessor's instance lock so both versions cannot play audio.
    let lockName=launcher.probe ? "local.ark.launcher.client07.probe" : "local.ark.launcher.client06.lock"
    let url=FileManager.default.temporaryDirectory.appendingPathComponent(lockName)
    single=open(url.path,O_CREAT|O_RDWR|O_NOFOLLOW,0o600)
    guard single>=0,flock(single,LOCK_EX|LOCK_NB)==0 else{exit(0)}
    application.setActivationPolicy(.accessory)
}
application.delegate=launcher
application.run()
