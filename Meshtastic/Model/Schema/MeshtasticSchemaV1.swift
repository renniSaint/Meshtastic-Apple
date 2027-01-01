//
//  MeshtasticSchemaV1.swift
//  Meshtastic
//
//  Initial SwiftData schema version capturing the baseline model state.
//

import Foundation
import SwiftData

enum MeshtasticSchemaV1: VersionedSchema {
	static var versionIdentifier = Schema.Version(1, 0, 0)

	static var models: [any PersistentModel.Type] {
		models(waypoint: WaypointEntity.self)
	}

	static func models(waypoint: any PersistentModel.Type) -> [any PersistentModel.Type] {
		[
			// Core entities
			NodeInfoEntity.self,
			UserEntity.self,
			MyInfoEntity.self,
			MessageEntity.self,
			ChannelEntity.self,
			ChannelConversationEntity.self,
			PositionEntity.self,
			waypoint,
			DeviceMetadataEntity.self,
			TelemetryEntity.self,
			PaxCounterEntity.self,
			TraceRouteEntity.self,
			TraceRouteHopEntity.self,
			TraceRouteNodePositionEntity.self,
			RouteEntity.self,
			LocationEntity.self,
			NeighborLinkEntity.self,
			// Device hardware & firmware entities
			DeviceHardwareEntity.self,
			DeviceHardwareImageEntity.self,
			DeviceHardwareTagEntity.self,
			DeviceLinkEntity.self,
			FirmwareReleaseEntity.self,
			EventFirmwareEntity.self,
			// Config entities
			AmbientLightingConfigEntity.self,
			AudioConfigEntity.self,
			BluetoothConfigEntity.self,
			CannedMessageConfigEntity.self,
			DetectionSensorConfigEntity.self,
			DeviceConfigEntity.self,
			DisplayConfigEntity.self,
			ExternalNotificationConfigEntity.self,
			LoRaConfigEntity.self,
			MeshBeaconConfigEntity.self,
			BroadcastTargetEntity.self,
			MQTTConfigEntity.self,
			NeighborInfoConfigEntity.self,
			NetworkConfigEntity.self,
			PaxCounterConfigEntity.self,
			PositionConfigEntity.self,
			PowerConfigEntity.self,
			RangeTestConfigEntity.self,
			RTTTLConfigEntity.self,
			SecurityConfigEntity.self,
			SerialConfigEntity.self,
			StatusMessageConfigEntity.self,
			StoreForwardConfigEntity.self,
			TAKConfigEntity.self,
			TelemetryConfigEntity.self,
			// Discovery entities
			DiscoverySessionEntity.self,
			DiscoveryPresetResultEntity.self,
			DiscoveredNodeEntity.self,
			DiscoveredBeaconEntity.self
		]
	}

	// Frozen so existing stores can migrate when waypoint routing is introduced.
	@Model
	final class WaypointEntity {
		var created: Date?
		var createdBy: Int64 = 0
		var expire: Date?
		var icon: Int64 = 0
		var id: Int64 = 0
		var lastUpdated: Date?
		var lastUpdatedBy: Int64 = 0
		var latitudeI: Int32 = 0
		var locked: Bool = false
		var isLocal: Bool = false
		var longDescription: String?
		var longitudeI: Int32 = 0
		var name: String?
		var geofenceRadius: Int = 0
		var hasBoundingBox: Bool = false
		var boundingBoxLatitudeNorthI: Int32 = 0
		var boundingBoxLatitudeSouthI: Int32 = 0
		var boundingBoxLongitudeEastI: Int32 = 0
		var boundingBoxLongitudeWestI: Int32 = 0
		var notifyOnEnter: Bool = false
		var notifyOnExit: Bool = false
		var notifyFavoritesOnly: Bool = false
		init() {}
	}
}
