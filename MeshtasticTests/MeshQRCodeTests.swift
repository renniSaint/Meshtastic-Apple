import MeshtasticProtobufs
import Testing
import UIKit
import CoreImage
@testable import Meshtastic

struct MeshQRCodeTests {
	private let url = "https://meshtastic.org/e/#CgcSAQE6AggNEg4IARAEOAFAA0gBUBVoAQ"

	private func scan(_ image: CGImage) throws -> String? {
		let detector = try #require(CIDetector(
			ofType: CIDetectorTypeQRCode,
			context: CIContext(options: [.useSoftwareRenderer: true]),
			options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]
		))
		let features = detector.features(in: CIImage(cgImage: image))
		return (features.first as? CIQRCodeFeature)?.messageString
	}

	@Test func sharedImages() throws {
		var node = NodeInfo()
		node.num = 0x12345678
		node.user.longName = "Trail Station"
		node.user.shortName = "TRAL"
		node.user.publicKey = Data(repeating: 9, count: 32)
		let contact = try #require(ShareContactQR.urlString(for: node, manuallyVerified: false))
		let dense = url + String(repeating: "b", count: 400)
		for text in [url, url + "?add=true", contact, dense] {
			let image = try #require(MeshQRCode.shareImage(text).cgImage)
			#expect(try scan(image) == text)
		}
	}

	@Test func printedChannels() throws {
		let code = try #require(try MeshQRCode(url, printSide: NameTagRenderer.headDots))
		#expect(code.hasMark)
		let content = ChannelLabelContent(url: url, channelSet: ChannelSet(), replaces: true)
		let strip = try #require(try ChannelLabelRenderer.image(for: content, lengthDots: 320))
		let card = try #require(try ChannelLabelRenderer.cardImage(for: content))
		let badge = try #require(try BadgeRenderer.channelImage(for: content, lengthDots: 556))
		for image in [strip, card, badge] {
			#expect(try scan(image) == url)
		}
	}

	@Test func denseLabels() throws {
		let dense = url + String(repeating: "a", count: 45)
		let code = try #require(try MeshQRCode(dense, printSide: NameTagRenderer.headDots))
		#expect(!code.hasMark)
		#expect(throws: ChannelLabelRenderer.Failure.qrTooBig) {
			try MeshQRCode(url + String(repeating: "b", count: 300), printSide: NameTagRenderer.headDots)
		}
	}
}
