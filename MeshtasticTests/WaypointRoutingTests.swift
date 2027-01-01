import Foundation
import MeshtasticProtobufs
import SwiftData
import Testing
@testable import Meshtastic

struct WaypointRoutingTests {
	@Test func packetAddresses() throws {
		var waypoint = Waypoint()
		waypoint.id = 42
		waypoint.latitudeI = 100
		let sender: UInt32 = 123
		let primary = try AccessoryManager.waypointPacket(waypoint, from: sender)
		#expect(primary.channel == 0)
		#expect(primary.to == UInt32.max)
		for destination: UInt32 in [UInt32.max, 0xFEED_BEEF] {
			let packet = try AccessoryManager.waypointPacket(waypoint, from: sender, channel: 7, destination: destination)
			#expect(packet.from == sender)
			#expect(packet.channel == 7)
			#expect(packet.to == destination)
			#expect(packet.wantAck)
			#expect(packet.decoded.portnum == .waypointApp)
			#expect(try Waypoint(serializedBytes: packet.decoded.payload) == waypoint)
		}
	}

	@Test @MainActor func migrateLegacyWaypoint() throws {
		let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
		try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
		defer { try? FileManager.default.removeItem(at: directory) }
		let url = directory.appendingPathComponent("waypoints.store")
		do {
			let schema = Schema(versionedSchema: MeshtasticSchemaV1.self)
			let store = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
			let waypoint = MeshtasticSchemaV1.WaypointEntity()
			waypoint.id = 42
			store.mainContext.insert(waypoint)
			try store.mainContext.save()
		}
		let schema = Schema(versionedSchema: MeshtasticSchema.current)
		let migrated = try ModelContainer(for: schema, migrationPlan: MeshtasticMigrationPlan.self,
										  configurations: ModelConfiguration(schema: schema, url: url))
		let saved = try #require(migrated.mainContext.fetch(FetchDescriptor<WaypointEntity>()).first)
		#expect(saved.id == 42)
		#expect(saved.channelIndex == 0)
		#expect(saved.destination == Int64(UInt32.max))
	}
}
