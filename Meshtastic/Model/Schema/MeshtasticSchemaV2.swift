import SwiftData

enum MeshtasticSchemaV2: VersionedSchema {
	static var versionIdentifier = Schema.Version(2, 0, 0)

	static var models: [any PersistentModel.Type] {
		MeshtasticSchemaV1.models(waypoint: WaypointEntity.self)
	}
}
