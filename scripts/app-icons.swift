// Extracts the icon of every app listed in public/index.html into public/icons/<slug>.webp.
//
//   swift scripts/app-icons.swift           # only apps without an icon yet
//   swift scripts/app-icons.swift --force   # redo all of them
//
// Run from the repo root. Needs cwebp (brew install webp).

import AppKit

let size = 128 // pixels; shown at 48px, so this covers 2x and most 3x screens
let force = CommandLine.arguments.contains("--force")

// Card title -> .app name, where they differ.
let appNames = [
  "DeltaWalker": "DeltaWalker Classic",
  "Devin Desktop": "Devin",
  "Duplicate File Finder": "Duplicate File Finder 9",
  "Spark": "Spark Desktop",
  "T3 Code": "T3 Code (Beta)",
]

// Same slug as `iconKey` in index.html.
func slug(_ s: String) -> String {
  s.lowercased()
    .replacingOccurrences(of: "[^a-z0-9]+", with: "-", options: .regularExpression)
    .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
}

func findApp(_ name: String) -> String? {
  let dirs = ["/Applications", "/Applications/Utilities", NSHomeDirectory() + "/Applications"]
  return dirs.map { "\($0)/\(name).app" }.first { FileManager.default.fileExists(atPath: $0) }
}

func png(for path: String) -> Data? {
  let icon = NSWorkspace.shared.icon(forFile: path)
  guard let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)
  else { return nil }
  rep.size = NSSize(width: size, height: size)
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  NSGraphicsContext.current?.imageInterpolation = .high
  icon.draw(in: NSRect(x: 0, y: 0, width: size, height: size), from: .zero, operation: .copy, fraction: 1)
  NSGraphicsContext.restoreGraphicsState()
  return rep.representation(using: .png, properties: [:])
}

func run(_ args: [String]) -> Bool {
  let p = Process()
  p.executableURL = URL(fileURLWithPath: "/usr/bin/env")
  p.arguments = args
  p.standardOutput = FileHandle.nullDevice
  p.standardError = FileHandle.nullDevice
  do { try p.run() } catch { return false }
  p.waitUntilExit()
  return p.terminationStatus == 0
}

// App names come from the `name: '...'` fields, which only the APPS list uses.
guard let html = try? String(contentsOfFile: "public/index.html", encoding: .utf8) else {
  print("Run this from the repo root (public/index.html not found).")
  exit(1)
}
let regex = try! NSRegularExpression(pattern: "name: '([^']+)'")
let names = regex.matches(in: html, range: NSRange(html.startIndex..., in: html)).map {
  String(html[Range($0.range(at: 1), in: html)!])
}

try? FileManager.default.createDirectory(atPath: "public/icons", withIntermediateDirectories: true)
let tmp = NSTemporaryDirectory() + "app-icon.png"
var made = 0, skipped = 0, missing: [String] = []

for name in names {
  let out = "public/icons/\(slug(name)).webp"
  if !force && FileManager.default.fileExists(atPath: out) { skipped += 1; continue }
  guard let app = findApp(appNames[name] ?? name), let data = png(for: app) else {
    missing.append(name); continue
  }
  try? data.write(to: URL(fileURLWithPath: tmp))
  if run(["cwebp", "-quiet", "-q", "90", "-alpha_q", "100", tmp, "-o", out]) {
    made += 1
  } else {
    missing.append(name + " (cwebp failed)")
  }
}

print("Made \(made), kept \(skipped) existing, \(names.count) apps in public/index.html.")
if !missing.isEmpty { print("No icon for: " + missing.joined(separator: ", ")) }
