import UIKit

/// Shared raster for channel labels and the images shown and exported by Share.
struct MeshQRCode {
	private let modules: [[Bool]]
	let hasMark: Bool

	init?(_ text: String, printSide: Int? = nil) throws {
		// Prefer a centered mark. Versions 7–13 have a central alignment pattern,
		// so place the mark above it. Leave denser symbols intact.
		let high = NameTagRenderer.qrMatrix(text, correctionLevel: "H")
		if let high, high.count <= 41 {
			modules = high
			hasMark = true
		} else if let quartile = NameTagRenderer.qrMatrix(text, correctionLevel: "Q"), quartile.count <= 41 {
			modules = quartile
			hasMark = true
		} else if let high, high.count <= 69, (printSide ?? Int.max) >= (high.count + 2) * 2 {
			modules = high
			hasMark = true
		} else {
			// Preserve the original capacity when higher correction would make the
			// code too dense for the printer or display.
			guard let plain = NameTagRenderer.qrMatrix(text, correctionLevel: printSide == nil ? "M" : "L") else { return nil }
			modules = plain
			hasMark = false
		}
		if let printSide, (modules.count + 2) * 2 > printSide {
			throw ChannelLabelRenderer.Failure.qrTooBig
		}
	}

	/// Whole printer dots per module, including the label's one-module margin.
	func printWidth(side: Int) -> Int {
		let count = modules.count + 2
		return (side / count) * count
	}

	func draw(on canvas: NameTagCanvas, x: Int, y: Int, side: Int) {
		canvas.drawQR(modules, x: x, y: y, side: side)
		guard hasMark else { return }
		let dot = side / (modules.count + 2)
		let centerX = x + side / 2
		let centerY = y + side / 2
		let width = (modules.count / 8 * 2 + 1) * dot
		let height = (modules.count / 12 * 2 + 1) * dot
		let top = modules.count <= 41 ? centerY - height / 2 : centerY - 4 * dot - height
		canvas.fill(x: centerX - width / 2, y: top, width: width, height: height, gray: 1)
		let markHeight = (width - 2 * dot) / 2
		let right = centerX + NameTagCanvas.markWidth(height: markHeight) / 2
		canvas.drawMark(height: markHeight, right: right, bottom: top + (height + markHeight) / 2)
	}

	static func shareImage(_ text: String) -> UIImage {
		guard let code = try? MeshQRCode(text) else { return UIImage(systemName: "xmark.circle") ?? UIImage() }
		// Keep four clear modules around exported images.
		let scale = 12
		let side = (code.modules.count + 8) * scale
		guard let canvas = NameTagCanvas(width: side, height: side) else { return UIImage() }
		let inset = 3 * scale
		code.draw(on: canvas, x: inset, y: inset, side: side - 2 * inset)
		guard let image = canvas.image() else { return UIImage() }
		return UIImage(cgImage: image)
	}
}
