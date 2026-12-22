// Keep holding after the quit and the app opens again: a restart in one press, and the way back when the hold quit the
// wrong app. Only the timing is here, with no clock and no AppKit of its own; main.swift acts on it.
//
// - Nothing shows while the app is still running: it may be asking about unsaved work, or take its time.
// - Then half a second of nothing: whoever only wanted to quit sees the app go and lets go of the keys in that time, so a
//   plain quit looks as it always did. Counted from the moment the app is gone, not from the quit, because a slow app is
//   watched until it goes.
// - Then the sign and its ring, as long as the first one. Letting go at any point stops it.

struct Reopen {
    enum Step { case wait, show, open, stop }
    static let pause = 0.5
    static let limit = 10.0   // an app that has not quit by then is not going to: it asks something, or hangs

    let hold: Double
    let quitAt: Double
    private var last: Double
    private var goneAt: Double?
    private var due: Double?   // when the shown ring is full

    init(hold: Double, quitAt: Double) { self.hold = hold; self.quitAt = quitAt; last = quitAt }

    mutating func step(_ now: Double, held: Bool, gone: Bool) -> Step {
        // After a stall of the main thread the key's release may still wait to be delivered: 0.1 s for it to arrive,
        // as in the first hold.
        let stalled = now - last > 0.1
        last = now
        guard held else { return .stop }
        if let due {
            if stalled { self.due = max(due, now + 0.1) }
            return now >= self.due! ? .open : .wait
        }
        guard gone else { return now - quitAt > Self.limit ? .stop : .wait }
        if goneAt == nil { goneAt = now }
        if stalled { goneAt = max(goneAt!, now + 0.1 - Self.pause) }
        guard now >= goneAt! + Self.pause else { return .wait }
        due = now + hold
        return .show
    }
}
