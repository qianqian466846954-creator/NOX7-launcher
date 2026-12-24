import AppKit
let ws=NSWorkspace.shared
let id="local.ark.launcher.client07"
let url=Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("方舟启动器_v07.app")
guard NSRunningApplication.runningApplications(withBundleIdentifier:id).isEmpty else {exit(0)}
guard Bundle(url:url)?.bundleIdentifier == id else {fputs("Keep both apps together\n",stderr);exit(1)}
let config=NSWorkspace.OpenConfiguration()
config.activates=false
config.createsNewApplicationInstance=false
config.arguments=["--watch"]
ws.openApplication(at:url,configuration:config) { a,e in exit(a?.bundleIdentifier == id ? 0:1) }
dispatchMain()
