import AppKit

let output = URL(fileURLWithPath: CommandLine.arguments[1])
let rows = [
    ["品項", "Quantity", "Amount"],
    ["凍檸茶", "12", "38.50"],
    ["燕麥奶", "", "24.00"],
    ["Sparkling Water", "3", "19.20"]
]
let width = 900
let height = 310
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height,
                              bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                              colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
NSColor.white.setFill()
NSBezierPath(rect: NSRect(x: 0, y: 0, width: width, height: height)).fill()
for (rowIndex, row) in rows.enumerated() {
    for (columnIndex, value) in row.enumerated() {
        let pos = NSPoint(x: [35.0, 390.0, 670.0][columnIndex], y: Double(240 - rowIndex * 62))
        (value as NSString).draw(at: pos, withAttributes: [
            .font: NSFont.systemFont(ofSize: 31),
            .foregroundColor: NSColor.black
        ])
    }
}
NSGraphicsContext.restoreGraphicsState()
try bitmap.representation(using: .png, properties: [:])!.write(to: output)
