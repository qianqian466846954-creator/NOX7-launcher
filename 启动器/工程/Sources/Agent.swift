import AppKit
import AVFoundation

extension Launcher {
    func status(_ value:String) {
        guard stateItem.title != value else{return}
        stateItem.title=value
        tray?.button?.toolTip="方舟 07 · "+value
        if probe { print("state",value);fflush(stdout) }
    }
    func makeStatusMenu()->NSMenu {
        let menu=NSMenu()
        // Actionless items hosting embedded views are disabled by automatic validation.
        menu.autoenablesItems=false
        stateItem.isEnabled=false
        menu.addItem(stateItem)
        menu.addItem(.separator())
        for (label,selector) in [("播放开场",#selector(manual)),("结束本次开场",#selector(cancel)),("隐藏 / 恢复壁纸",#selector(toggle)),("壁纸浅色 / 深色",#selector(theme)),("退出 CODE X - BAILI",#selector(quit))] {
            menu.addItem(withTitle:label,action:selector,keyEquivalent:"").target=self
        }
        installOpacityRows(menu)
        return menu
    }
    func installAgent() {
        tray=NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
        tray?.button?.title="CODE X - BAILI"
        tray?.menu=makeStatusMenu()
        let c=NSWorkspace.shared.notificationCenter
        for event in [NSWorkspace.didLaunchApplicationNotification,NSWorkspace.didTerminateApplicationNotification,NSWorkspace.didActivateApplicationNotification,NSWorkspace.didDeactivateApplicationNotification,NSWorkspace.activeSpaceDidChangeNotification,NSWorkspace.willSleepNotification,NSWorkspace.sessionDidResignActiveNotification,NSWorkspace.didWakeNotification,NSWorkspace.sessionDidBecomeActiveNotification] {
            observers.append(c.addObserver(forName:event,object:nil,queue:.main){ [weak self] note in
                guard let self else{return}
                if event == NSWorkspace.willSleepNotification || event == NSWorkspace.sessionDidResignActiveNotification {
                    self.suspended=true; self.cancel();self.wall.reset();return
                }
                if event == NSWorkspace.didWakeNotification || event == NSWorkspace.sessionDidBecomeActiveNotification {
                    self.suspended=false; self.refresh(baseline:true);return
                }
                if event == NSWorkspace.activeSpaceDidChangeNotification || event == NSWorkspace.didDeactivateApplicationNotification {
                    self.wall.hide("focus")
                    DispatchQueue.main.async { [weak self] in self?.updateCover() }
                    return
                }
                guard let changed=note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else{return}
                if event == NSWorkspace.didActivateApplicationNotification && changed.bundleIdentifier != self.settings.clientID {
                    self.updateCover(front:changed.processIdentifier)
                }
                if changed.bundleIdentifier=="local.ark.overlay.live02" {
                    self.wall.reset(); self.refresh();return
                }
                guard changed.bundleIdentifier==self.settings.clientID else{return}
                if event == NSWorkspace.didTerminateApplicationNotification {self.departed(changed.processIdentifier);return}
                self.refresh()
                if event == NSWorkspace.didActivateApplicationNotification {
                    self.updateCover(front:changed.processIdentifier)
                    self.poll()
                }
            })
        }
        refresh(baseline:true)
        let t=Timer(timeInterval:0.25,repeats:true){[weak self] _ in self?.poll()}
        t.tolerance=0.004
        timer=t;RunLoop.main.add(t,forMode:.common)
    }
    func departed(_ pid:pid_t){
        guard session.pid==pid else{return}
        client=nil
        wall.reset()
        if session.handle(.ended(pid)) == .cancel || playback != nil {releaseMovie()}
        status("等待下次启动 ChatGPT")
    }
    func refresh(baseline:Bool=false){
        if test {return}
        legacy = NSRunningApplication.runningApplications(withBundleIdentifier:"local.ark.overlay.live02").contains{!$0.isTerminated}
        let candidates=NSRunningApplication.runningApplications(withBundleIdentifier:settings.clientID).filter{!$0.isTerminated && $0.activationPolicy == .regular}
        if let current=client, current.isTerminated {departed(current.processIdentifier)}
        ambiguous=candidates.count>1
        guard candidates.count==1,let target=candidates.first else{return}
        if let old=session.pid,old != target.processIdentifier {departed(old)}
        client=target
        let pid=target.processIdentifier
        let action=session.handle((baseline || suspended || probe) ? .baseline(pid):.appeared(pid))
        if action == .start {beginMovie()}
    }
    func poll(){
        guard !test else{return}
        let now=CACurrentMediaTime()
        if now>=nextScan {
            nextScan=now+0.7; refresh()
        }
        let fast = !suspended && !probe && !session.playing && !legacy && !ambiguous && !wall.blocked && client?.isActive == true
        let interval:Double=fast ? 0.025:(session.playing ? 0.05:0.25)
        if session.playing {updateCover()}
        if timer?.timeInterval != interval {
            timer?.invalidate()
            let t=Timer(timeInterval:interval,repeats:true){[weak self] _ in self?.poll()}
            t.tolerance=interval*0.12
            RunLoop.main.add(t,forMode:.common)
            timer=t
        }
        guard !suspended,!probe,!session.playing else{return}
        if legacy {wall.hide("v2");status("旧版壁纸运行中 · 退出旧版后自动接管");return}
        if ambiguous {wall.hide("multiple");status("等待唯一的 ChatGPT 进程");return}
        guard let client,!client.isTerminated else{wall.hide("no client");status("已监听 · 等待 ChatGPT 启动");return}
        if !wall.blocked && !wall.art.hasInk {
            if wall.panel.isVisible || wall.art.player.rate != 0 { wall.reset() }
            status(client.isActive ? "壁纸已开启" : "已监听 · 等待 ChatGPT 主窗口")
            return
        }
        wall.tick(client)
        status(wall.blocked ? "壁纸暂停 · 开场监听中" : wall.panel.isVisible ? "壁纸已开启" : "已监听 · 等待 ChatGPT 主窗口")
    }
    @objc func quit(){NSApp.terminate(nil)}
    @objc func toggle(){wall.blocked.toggle();wall.reset()}
    func installOpacityRows(_ menu:NSMenu){
        let art=wall.art
        let quit=menu.items.last!
        menu.removeItem(quit)
        menu.addItem(.separator())
        OpacityRow("人物不透明度",value:art.faceLevel) { [weak art] n in art?.setOpacity(n,portrait:true) }.append(to:menu)
        OpacityRow("代码不透明度",value:art.codeLevel) { [weak art] n in art?.setOpacity(n,portrait:false) }.append(to:menu)
        menu.addItem(.separator())
        menu.addItem(quit)
    }
    @objc func theme(){
        wall.art.dark.toggle();wall.art.style()
        let rows=tray?.menu?.items.compactMap{$0.view as? OpacityRow} ?? []
        for (row,n) in zip(rows,[wall.art.faceLevel,wall.art.codeLevel]) {row.refresh(n)}
    }
    @objc func cancel(){
        guard session.playing else{return}
        _=session.handle(.finish)
        releaseMovie()
    }
    @objc func manual(){
        guard !test,!probe,!suspended else{return}
        if session.handle(.manual) == .start {beginMovie()}
        else if flow.phase != .entering {present()}
    }
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows:Bool)->Bool {
        if CACurrentMediaTime()-boot>0.8 {manual()}
        return false
    }
    func present(){
        guard !test,!probe,session.playing,let surface,flow.phase != .entering else{return}
        // Only initial presentation and explicit user requests activate us.
        // Foreground events after this point only change order and level.
        surface.hidesOnDeactivate=false
        surface.collectionBehavior=[.moveToActiveSpace,.fullScreenAuxiliary]
        NSApp.presentationOptions=[.autoHideDock,.autoHideMenuBar]
        NSApp.activate()
        if coverAllowed {
            Cover.apply(true,to:surface,hiddenTest:false)
            if NSApp.isActive {surface.makeKey()}
        }
    }
    func applicationDidBecomeActive(_ notification:Notification) {
        updateCover(front:getpid())
        if !test,session.playing,flow.phase != .entering {surface?.makeKey()}
    }
    func beginMovie(){
        guard (!test || bridge),!probe,session.playing else{return}
        wall.reset()
        if !test && ["local.ark.launcher.client05","local.ark.launcher.review05"].contains(where:{!NSRunningApplication.runningApplications(withBundleIdentifier:$0).isEmpty}){
            _=session.handle(.finish)
            let alert=NSAlert()
            alert.messageText="请先退出正在播放的 v05，再从「方舟 07」选择播放开场。"
            alert.runModal()
            return
        }
        releaseMovie()
        status("开场播放中")
        do{try prepare()}catch{fail(error.localizedDescription);return}
        if bridge {Cover.apply(true,to:surface,hiddenTest:true)}
        present()
        playback.play()
    }
    func releaseMovie(){
        flight?.stop();flight=nil
        if session.playing || !wall.panel.isVisible {wall.cancelPrime()}
        externalToken=UUID()
        if !test {NSApp.presentationOptions=[]}
        surface?.orderOut(nil)
        surface?.contentView=nil
        playback?.send=nil;playback?.fail=nil;playback?.stop()
        stage=nil;surface=nil;playback=nil
        lastTarget=nil;stableSamples=0
    }
}
