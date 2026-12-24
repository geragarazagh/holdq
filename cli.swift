// Command line interface for HoldQ: inspect quit-protection status and active ⌘Q keycode.
// Run as holdq-cli (symlink to HoldQ.app/Contents/MacOS/HoldQ) or as HoldQ with subcommands:
//
//   holdq-cli status [--json]
//   holdq-cli --keycode
//   holdq-cli --version | --help

import AppKit
import ServiceManagement

private let holdqCliName = "holdq-cli"

private let hqAppBundle: Bundle = {
    // executableURL, not argv[0]: run by name from PATH (the Homebrew symlink) argv[0] is the bare name, and the bundle
    // three levels above it is the current folder's, not the app's (measured 2026-11-23: version 0, settings unread).
    let real = (Bundle.main.executableURL ?? URL(fileURLWithPath: CommandLine.arguments[0])).resolvingSymlinksInPath()
    let appURL = real.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    return Bundle(url: appURL) ?? .main
}()

// The running app answers `status` itself, over a CFMessagePort named after its bundle id: whether it holds ⌘Q now, by
// which key and at what version. A process in the list proves none of that (a failed registration, a hung copy, a bundle
// replaced under it).
private let hqPort = "\(hqAppBundle.bundleIdentifier ?? "com.geragaraza.holdq").status" as CFString
private var hqState: (() -> (key: Int, error: OSStatus, held: Bool))?

@MainActor func serveStatus(_ state: @escaping () -> (key: Int, error: OSStatus, held: Bool)) {
    hqState = state
    let port = CFMessagePortCreateLocal(nil, hqPort, { _, _, _, _ in
        guard let s = hqState?(),
              let d = try? JSONSerialization.data(withJSONObject: ["version": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") ?? "0",
                                                                   "quitKeyCode": s.key, "error": Int(s.error), "held": s.held, "holdSeconds": holdTime]) else { return nil }
        return Unmanaged.passRetained(d as CFData)
    }, nil, nil)
    if let port { CFRunLoopAddSource(CFRunLoopGetMain(), CFMessagePortCreateRunLoopSource(nil, port, 0), .commonModes) }
}

private func hqAsk(within left: Double) -> [String: Any]? {
    guard let port = CFMessagePortCreateRemote(nil, hqPort) else { return nil }
    var reply: Unmanaged<CFData>?
    guard CFMessagePortSendRequest(port, 0, nil, left / 2, left / 2, CFRunLoopMode.defaultMode.rawValue, &reply) == kCFMessagePortSuccess,
          let data = reply?.takeRetainedValue() else { return nil }
    return (try? JSONSerialization.jsonObject(with: data as Data)) as? [String: Any]
}

private func hqFail(_ s: String) -> Never {
    FileHandle.standardError.write(Data((s + "\n").utf8))
    exit(1)
}

private func hqJSON(_ obj: Any) -> Never {
    guard let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]),
          let text = String(data: data, encoding: .utf8) else { hqFail("Could not encode JSON.") }
    print(text)
    exit(0)
}

private func hqRunning() -> Bool {
    guard let id = hqAppBundle.bundleIdentifier else { return false }
    return NSRunningApplication.runningApplications(withBundleIdentifier: id).contains { $0.processIdentifier != getpid() }
}

@MainActor func runHoldQCLI(_ rawArgs: [String]) -> Bool {
    let exe = hqAppBundle.object(forInfoDictionaryKey: "CFBundleExecutable") as? String ?? "HoldQ"
    let named = URL(fileURLWithPath: rawArgs[0]).lastPathComponent != exe
    let rest = Array(rawArgs.dropFirst())
    let usage = """
    Usage: \(holdqCliName) status [--json]      prints version, running state, whether ⌘Q is held back now, hold
                                         duration, mapped ⌘Q keycode and Open at Login
           \(holdqCliName) --keycode            prints the virtual keycode for ⌘Q in the current layout
           \(holdqCliName) --version | --help
    """
    var guiFlags: Set<String> = ["--login", "--background"]
    #if TRACE
    guiFlags.insert("--dark"); guiFlags.insert("--report"); guiFlags.insert("--light")
    #endif
    guard let cmd = rest.first else {
        if named { print(usage); exit(0) }
        return false
    }
    switch cmd {
    case "--help", "-h":
        print(usage); exit(0)
    case "--version", "-V":
        let v = hqAppBundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
        print("HoldQ \(v)"); exit(0)
    case "--keycode":
        guard rest.count == 1 else { hqFail(usage) }
        print(quitKeyCode()); exit(0)
    case "status":
        break
    default:
        // A single dash passes: AppKit takes such arguments (-AppleLanguages …).
        if named || !cmd.hasPrefix("-") || (cmd.hasPrefix("--") && !guiFlags.contains(cmd)) { hqFail(usage) }
        return false
    }
    let tail = Array(rest.dropFirst())
    let json = tail == ["--json"]
    guard tail.isEmpty || json else { hqFail(usage) }
    // A copy just started answers once it is up, a hung one never: 3 s in all.
    let end = CFAbsoluteTimeGetCurrent() + 3
    var app = hqAsk(within: 3)
    while app == nil, hqRunning(), case let left = end - CFAbsoluteTimeGetCurrent(), left > 0.2 { usleep(100_000); app = hqAsk(within: left - 0.1) }
    let version = app?["version"] as? String ?? hqAppBundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
    let running = app != nil || hqRunning()
    // Asked and not answered is neither: null and "unknown", said on stderr.
    let error = app?["error"] as? Int
    let active: Bool? = app == nil && running ? nil : app?["held"] as? Bool ?? (error == 0)
    if active == nil { FileHandle.standardError.write(Data("HoldQ runs but did not answer within 3 s: hung, or older than 0.5.\n".utf8)) }
    let hold = app?["holdSeconds"] as? Double ?? holdTime
    let code = app?["quitKeyCode"] as? Int ?? quitKeyCode()
    let login = SMAppService.agent(plistName: "\(hqAppBundle.bundleIdentifier ?? "com.geragaraza.holdq").login.plist").status == .enabled
    if json {
        hqJSON([
            "version": version,
            "running": running,
            "active": active as Any? ?? NSNull(),
            "error": error as Any? ?? NSNull(),
            "letGo": active.map { !$0 && running && error == 0 } as Any? ?? NSNull(),
            "holdSeconds": active == nil ? NSNull() : hold as Any,
            "quitKeyCode": code,
            "openAtLogin": login,
        ])
    }
    print("version: \(version)")
    print("running: \(running ? "yes" : "no")")
    print("active: \(active.map { $0 ? "yes" : "no" } ?? "unknown")\(active == false && error == 0 ? " (a remote desktop or a virtual machine is in front)" : "")")
    if let error, error != 0 { print("error: \(error)") }
    print("holdSeconds: \(active == nil ? "unknown" : "\(hold)")")
    print("quitKeyCode: \(code)")
    print("openAtLogin: \(login ? "yes" : "no")")
    exit(0)
}
