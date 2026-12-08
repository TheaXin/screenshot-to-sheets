import Foundation
import Vision
import ImageIO

struct CellPiece {
    let text: String
    let box: CGRect
}

enum TableError: LocalizedError {
    case unreadableImage, noText
    var errorDescription: String? {
        switch self {
        case .unreadableImage: "无法打开截图。"
        case .noText: "没有识别到文字，请框选清晰的表格区域。"
        }
    }
}

func median(_ values: [CGFloat]) -> CGFloat {
    let sorted = values.sorted()
    return sorted.isEmpty ? 0 : sorted[sorted.count / 2]
}

func recognizeTable(at url: URL) throws -> String {
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        throw TableError.unreadableImage
    }
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    let supported = try request.supportedRecognitionLanguages()
    request.recognitionLanguages = ["zh-Hans", "zh-Hant", "en-US"].filter(supported.contains)
    request.usesLanguageCorrection = false
    try VNImageRequestHandler(cgImage: image).perform([request])
    let observations = request.results ?? []
    guard !observations.isEmpty else { throw TableError.noText }

    let width = CGFloat(image.width)
    let height = CGFloat(image.height)
    func pixels(_ box: CGRect) -> CGRect {
        CGRect(x: box.minX * width, y: (1 - box.maxY) * height,
               width: box.width * width, height: box.height * height)
    }
    let typicalHeight = median(observations.map { pixels($0.boundingBox).height })
    let pieces = observations.flatMap { observation -> [CellPiece] in
        guard let candidate = observation.topCandidates(1).first else { return [] }
        let text = candidate.string
        let fallback = CellPiece(text: text, box: pixels(observation.boundingBox))
        let matches = text.ranges(of: /\S+/)
        guard matches.count > 1 else { return [fallback] }

        var groups: [CellPiece] = []
        for range in matches {
            guard let word = try? candidate.boundingBox(for: range) else {
                return [fallback]
            }
            let part = CellPiece(text: String(text[range]), box: pixels(word.boundingBox))
            if let last = groups.last, part.box.minX - last.box.maxX < typicalHeight * 0.8 {
                groups[groups.count - 1] = CellPiece(
                    text: last.text + " " + part.text, box: last.box.union(part.box))
            } else {
                groups.append(part)
            }
        }
        return groups
    }
    guard !pieces.isEmpty else { throw TableError.noText }
    return assembleTable(pieces, typicalHeight: typicalHeight)
}

private struct TableRow {
    var pieces: [CellPiece]
    var centerY: CGFloat { median(pieces.map { $0.box.midY }) }
}

func assembleTable(_ pieces: [CellPiece], typicalHeight: CGFloat) -> String {
    var rows: [TableRow] = []
    for piece in pieces.sorted(by: { $0.box.midY < $1.box.midY }) {
        if let row = rows.last, abs(row.centerY - piece.box.midY) <= typicalHeight * 0.54 {
            rows[rows.count - 1].pieces.append(piece)
        } else {
            rows.append(TableRow(pieces: [piece]))
        }
    }

    // Vertical whitespace common across rows marks a column boundary.
    let horizontal = pieces.map(\.box).sorted { $0.minX < $1.minX }
    guard let first = horizontal.first else { return "" }
    var edge = first.maxX
    var boundaries: [CGFloat] = []
    for box in horizontal.dropFirst() {
        let gap = box.minX - edge
        if gap >= typicalHeight * 0.85 {
            boundaries.append(edge + gap / 2)
        }
        edge = max(edge, box.maxX)
    }

    return rows.map { row in
        var cells = Array(repeating: "", count: boundaries.count + 1)
        for piece in row.pieces.sorted(by: { $0.box.minX < $1.box.minX }) {
            let index = boundaries.firstIndex(where: { piece.box.midX < $0 }) ?? boundaries.count
            let clean = piece.text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            cells[index] += cells[index].isEmpty ? clean : " " + clean
        }
        return cells.joined(separator: "\t")
    }.joined(separator: "\n")
}
