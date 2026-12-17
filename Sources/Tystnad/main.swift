import AppKit

final class Tystnad: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let bar = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let menu = NSMenu()
    private let settings = UserDefaults.standard
    private let music = "com.apple.Music"
    private var policy = LaunchPolicy(active: false)
    private var pending: [pid_t: NSRunningApplication] = [:]
    private var lastFailure = false
    private var conflict: Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: "se.hugrverk.notunes-local").isEmpty
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let existing = NSRunningApplication.runningApplications(withBundleIdentifier: music)
        policy = LaunchPolicy(active: settings.bool(forKey: "enabled"),
                              alreadyRunning: existing.map(\.processIdentifier))
        menu.autoenablesItems = false
        menu.delegate = self
        bar.menu = menu
        let events = NSWorkspace.shared.notificationCenter
        events.addObserver(self, selector: #selector(starting), name: NSWorkspace.willLaunchApplicationNotification, object: nil)
        events.addObserver(self, selector: #selector(starting), name: NSWorkspace.didLaunchApplicationNotification, object: nil)
        events.addObserver(self, selector: #selector(ended), name: NSWorkspace.didTerminateApplicationNotification, object: nil)
        updateMark()
        bar.isVisible = !settings.bool(forKey: "hideIcon")
        if settings.object(forKey: "enabled") == nil {
            DispatchQueue.main.async { self.bar.button?.performClick(nil) }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        bar.isVisible = true
        // A hidden icon needs a moment to get its place in the menu bar before the menu can open from it.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { self.bar.button?.performClick(nil) }
        return true
    }

    func menuDidClose(_ menu: NSMenu) {
        DispatchQueue.main.async { self.bar.isVisible = !self.settings.bool(forKey: "hideIcon") }
    }

    private func toggleIcon() {
        let hide = !settings.bool(forKey: "hideIcon")
        if hide {
            let alert = NSAlert()
            alert.messageText = tr("Hide the menu bar icon?", "Dölja ikonen i menyraden?")
            alert.informativeText = tr("Tystnad keeps running. Open the app again from Finder or Spotlight to show this menu.",
                                       "Tystnad fortsätter att köras. Öppna appen igen från Finder eller Spotlight för att visa menyn.")
            alert.addButton(withTitle: tr("Hide", "Dölj"))
            alert.addButton(withTitle: tr("Cancel", "Avbryt"))
            NSApp.activate()
            guard alert.runModal() == .alertFirstButtonReturn else { return }
        }
        settings.set(hide, forKey: "hideIcon")
        bar.isVisible = !hide
    }

    @objc private func starting(_ event: Notification) {
        guard let app = event.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
        if app.bundleIdentifier == "se.hugrverk.notunes-local" {
            pending.removeAll()
            updateMark()
            return
        }
        guard app.bundleIdentifier == music else { return }
        let pid = app.processIdentifier
        let response = policy.launch(bundle: app.bundleIdentifier, pid: pid)
        updateMark()
        guard response == .requestQuit, !conflict else { return }
        pending[pid] = app
        requestQuit(app, attempt: 0)
    }

    // Some applications cannot accept a normal quit request until launch finishes.
    private func requestQuit(_ app: NSRunningApplication, attempt: Int) {
        let pid = app.processIdentifier
        guard pending[pid] === app else { return }
        guard !app.isTerminated, policy.mode == .active, !conflict else {
            pending[pid] = nil
            return
        }
        if app.isFinishedLaunching && app.terminate() {
            pending[pid] = nil
            lastFailure = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                guard !app.isTerminated, self?.policy.mode == .active else { return }
                self?.lastFailure = true
                self?.updateMark()
            }
        } else if attempt < 10 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.requestQuit(app, attempt: attempt + 1)
            }
        } else {
            pending[pid] = nil
            lastFailure = true
            updateMark()
        }
    }

    @objc private func ended(_ event: Notification) {
        guard let app = event.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
        if app.bundleIdentifier == music {
            policy.ended(app.processIdentifier)
            pending[app.processIdentifier] = nil
            lastFailure = false
        }
        if app.bundleIdentifier == music || app.bundleIdentifier == "se.hugrverk.notunes-local" {
            DispatchQueue.main.async { self.updateMark() }
        }
    }

    private func setMode(_ mode: LaunchPolicy.Mode) {
        pending.removeAll()
        lastFailure = false
        policy.mode = mode
        settings.set(mode != .paused, forKey: "enabled")
        updateMark()
    }

    private var label: String {
        if conflict { return tr("Waiting for noTunes Local to quit", "Väntar på att noTunes Local avslutas") }
        if lastFailure { return tr("Music is still running", "Musik körs fortfarande") }
        switch policy.mode {
        case .active: return tr("Blocking active", "Blockering aktiv")
        case .paused: return tr("Blocking paused", "Blockering pausad")
        case .allowOnce: return tr("Next launch allowed", "Nästa start tillåten")
        }
    }

    private func updateMark() {
        let button = bar.button
        button?.image = menuMark("Tystnad", fallback: "waveform")
        button?.appearsDisabled = conflict || policy.mode == .paused
        button?.title = lastFailure ? "!" : policy.mode == .allowOnce ? "¹" : ""
        button?.toolTip = "Tystnad · " + label
        button?.setAccessibilityLabel("Tystnad · " + label)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.addItem(.sectionHeader(title: "Tystnad"))
        menu.note(label)
        if conflict {
            menu.note(tr("Quit the old utility before enabling.", "Avsluta den gamla appen först."))
        } else {
            menu.note(tr("Applies to new Music launches only.", "Gäller bara nya starter av Musik."))
        }
        menu.addItem(.separator())
        if policy.mode != .paused && !conflict {
            let once = policy.mode == .allowOnce
            menu.command(once ? tr("Cancel Allowance", "Ångra undantag") : tr("Allow Next Launch", "Tillåt nästa start"),
                         symbol: "forward.end") { [weak self] in self?.setMode(once ? .active : .allowOnce) }
        }
        if policy.mode == .paused {
            menu.command(tr("Enable Blocking…", "Aktivera blockering…"), symbol: "waveform") { [weak self] in
                let alert = NSAlert()
                alert.messageText = tr("Block new Music launches?", "Blockera nya starter av Musik?")
                alert.informativeText = tr("Tystnad asks Music to quit even if you open it yourself. A session already running will continue. Choose Allow Next Launch to listen once.",
                                           "Tystnad ber Musik avsluta även när du öppnar appen själv. En pågående session får fortsätta. Välj Tillåt nästa start för att lyssna en gång.")
                alert.addButton(withTitle: tr("Enable", "Aktivera"))
                alert.addButton(withTitle: tr("Cancel", "Avbryt"))
                NSApp.activate()
                if alert.runModal() == .alertFirstButtonReturn { self?.setMode(.active) }
            }.isEnabled = !conflict
        } else {
            menu.command(tr("Pause Blocking", "Pausa blockering"), symbol: "pause") { [weak self] in self?.setMode(.paused) }
        }
        menu.addItem(.separator())
        menu.command(tr("Hide Menu Bar Icon", "Dölj ikonen i menyraden")) { [weak self] in self?.toggleIcon() }
            .state = settings.bool(forKey: "hideIcon") ? .on : .off
        menu.addFooter("Tystnad")
    }
}

let app = NSApplication.shared
let delegate = Tystnad()
app.setActivationPolicy(.accessory)
app.delegate = delegate
app.run()
