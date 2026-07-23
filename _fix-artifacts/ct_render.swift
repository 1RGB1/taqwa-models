// Render a QCF line with CoreText (same engine as iOS) and dump visual glyph order.
import Foundation
import CoreText
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let args = CommandLine.arguments
guard args.count >= 4 else { fatalError("usage: ct_render <font.ttf> <hexcp,hexcp,...> <out.png>") }
let fontURL = URL(fileURLWithPath: args[1])
let cps = args[2].split(separator: ",").map { UInt32($0, radix: 16)! }
let outPath = args[3]

var err: Unmanaged<CFError>?
guard CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, &err) || true else { fatalError("reg") }
let descs = CTFontManagerCreateFontDescriptorsFromURL(fontURL as CFURL) as! [CTFontDescriptor]
let font = CTFontCreateWithFontDescriptor(descs[0], 60, nil)

var s = ""
for cp in cps { s.append(Character(UnicodeScalar(cp)!)) }
let attr = NSAttributedString(string: s, attributes: [kCTFontAttributeName as NSAttributedString.Key: font])
let line = CTLineCreateWithAttributedString(attr)
let runs = CTLineGetGlyphRuns(line) as! [CTRun]
print("runs: \(runs.count)")
for run in runs {
    let n = CTRunGetGlyphCount(run)
    var glyphs = [CGGlyph](repeating: 0, count: n)
    var positions = [CGPoint](repeating: .zero, count: n)
    var indices = [CFIndex](repeating: 0, count: n)
    CTRunGetGlyphs(run, CFRange(location: 0, length: n), &glyphs)
    CTRunGetPositions(run, CFRange(location: 0, length: n), &positions)
    CTRunGetStringIndices(run, CFRange(location: 0, length: n), &indices)
    let runFont = (CTRunGetAttributes(run) as NSDictionary)[kCTFontAttributeName] as! CTFont
    let fname = CTFontCopyPostScriptName(runFont) as String
    for i in 0..<n {
        print(String(format: "glyph[%d]=%d strIdx=%d x=%.1f font=%@", i, glyphs[i], indices[i], positions[i].x, fname))
    }
}
// Render to PNG
let width = 1400, height = 220
let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
ctx.textPosition = CGPoint(x: 40, y: 80)
CTLineDraw(line, ctx)
let img = ctx.makeImage()!
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: outPath) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, img, nil)
CGImageDestinationFinalize(dest)
print("saved \(outPath)")
