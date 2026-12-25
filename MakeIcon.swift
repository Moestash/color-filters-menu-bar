// Run with swift MakeIcon.swift, then iconutil -c icns .build/AppIcon.iconset -o AppIcon.icns
import AppKit

let folder = URL(fileURLWithPath: ".build/AppIcon.iconset")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
let space = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ hex: Int) -> CGColor {
    CGColor(colorSpace: space, components: [16,8,0].map { CGFloat((hex >> $0) & 255) / 255 } + [1])!
}
func render(_ size: Int) -> CGImage {
    let c = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                      bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    c.scaleBy(x: CGFloat(size)/1024, y: CGFloat(size)/1024)
    func fill(_ path: CGPath, _ colors: [Int], _ from: CGPoint, _ to: CGPoint) {
        c.saveGState()
        c.addPath(path)
        c.clip()
        let gradient = CGGradient(colorsSpace: space, colors: colors.map(color) as CFArray, locations: nil)!
        c.drawLinearGradient(gradient, start: from, end: to, options: [.drawsBeforeStartLocation,.drawsAfterEndLocation])
        c.restoreGState()
    }
    let tile = NSBezierPath(roundedRect: NSRect(x:100,y:100,width:824,height:824), xRadius:185,yRadius:185).cgPath
    c.saveGState()
    c.setShadow(offset: CGSize(width:0,height:-14), blur:25, color:CGColor(gray:0,alpha:0.32))
    c.addPath(tile)
    c.fillPath()
    c.restoreGState()
    fill(tile, [0x41435e,0x171930,0x0b0c1b], CGPoint(x:430,y:930),CGPoint(x:590,y:100))
    c.setLineWidth(6)
    c.setStrokeColor(CGColor(gray:1,alpha:0.2))
    c.addPath(tile)
    c.strokePath()
    c.setBlendMode(.plusLighter)
    func lens(_ x: CGFloat, _ y: CGFloat, _ colors: [Int]) {
        let circle = CGPath(ellipseIn:CGRect(x:x-185,y:y-185,width:370,height:370), transform:nil)
        fill(circle,colors,CGPoint(x:x-80,y:y+175),CGPoint(x:x+80,y:y-175))
        c.addPath(circle)
        c.setLineWidth(4)
        c.setStrokeColor(CGColor(gray:1,alpha:0.25))
        c.strokePath()
    }
    lens(512,648,[0xff5820,0xed0014,0xc80040])
    lens(390,432,[0x84ec00,0x00da24,0x00a960])
    lens(634,432,[0x009eff,0x0032ff,0x4400ce])
    return c.makeImage()!
}
for points in [16,32,128,256,512] {
    for scale in 1...2 {
        let name = "icon_\(points)x\(points)" + (scale == 2 ? "@2x" : "") + ".png"
        let rep = NSBitmapImageRep(cgImage:render(points*scale))
        try rep.representation(using:.png,properties:[:])!.write(to:folder.appendingPathComponent(name))
    }
}