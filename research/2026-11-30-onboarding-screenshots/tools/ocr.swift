// OCR every image passed on the command line with Apple's Vision framework.
// Prints one JSON object per image: lines sorted top to bottom, each with the
// text and its box height relative to the image (a proxy for font size).
// Build: swiftc -O ocr.swift -o <scratch>/ocr ; run: <scratch>/ocr assets/*/0*.jpg > notes/ocr.jsonl
import Foundation
import Vision
import AppKit

struct Line: Codable { let text: String; let y: Double; let x: Double; let h: Double }
struct Result: Codable { let file: String; let lines: [Line] }

for path in CommandLine.arguments.dropFirst() {
    guard let img = NSImage(contentsOfFile: path),
          let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { continue }
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.usesLanguageCorrection = true
    req.recognitionLanguages = ["en-US"]
    try? VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])
    var lines: [Line] = []
    for obs in req.results ?? [] {
        guard let top = obs.topCandidates(1).first else { continue }
        let b = obs.boundingBox
        lines.append(Line(text: top.string, y: ((1 - b.maxY) * 1000).rounded() / 1000, x: (b.minX * 1000).rounded() / 1000, h: (b.height * 1000).rounded() / 1000))
    }
    lines.sort { $0.y < $1.y }
    let r = Result(file: (path as NSString).lastPathComponent, lines: lines)
    let rel = path.components(separatedBy: "/assets/").last ?? path
    let out = Result(file: rel, lines: r.lines)
    if let data = try? JSONEncoder().encode(out), let s = String(data: data, encoding: .utf8) { print(s) }
}
