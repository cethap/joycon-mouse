// A window that writes down every pointer event it gets. Used by check-macos.sh.
import Cocoa
final class Pad: NSView {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    func note(_ s: String) { print(s); fflush(stdout) }
    override func mouseDown(with e: NSEvent) { note("down L \(e.clickCount)") }
    override func mouseUp(with e: NSEvent) { note("up L \(e.clickCount)") }
    override func mouseDragged(with e: NSEvent) { note("drag \(Int(e.locationInWindow.x)) \(Int(e.deltaX))") }
    override func rightMouseDown(with e: NSEvent) { note("down R") }
    override func rightMouseUp(with e: NSEvent) { note("up R") }
    override func otherMouseDown(with e: NSEvent) { note("down \(e.buttonNumber)") }
    override func otherMouseUp(with e: NSEvent) { note("up \(e.buttonNumber)") }
    override func scrollWheel(with e: NSEvent) { note("wheel \(e.scrollingDeltaY) \(e.hasPreciseScrollingDeltas)") }
}
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let w = NSWindow(contentRect: NSRect(x: 300, y: 300, width: 800, height: 300), styleMask: [.titled], backing: .buffered, defer: false)
w.title = "jcmouse: checking, do not touch"
w.contentView = Pad(); w.level = .screenSaver; w.orderFrontRegardless()
let h = NSScreen.screens[0].frame.height
print("at \(500) \(Int(h - 450))"); fflush(stdout)
DispatchQueue.main.asyncAfter(deadline: .now() + 15) { exit(0) }
app.run()
