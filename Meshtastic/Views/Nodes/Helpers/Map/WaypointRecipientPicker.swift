import SwiftUI

struct WaypointRecipientPicker: View {
	@Environment(\.dismiss) private var dismiss
	let nodes: [NodeInfoEntity]
	@Binding var destination: Int64
	@State private var searchText = ""

	private var matches: [NodeInfoEntity] {
		let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
		return nodes.filter { node in
			let user = node.user
			return query.isEmpty || [user?.localLongName, user?.longName, user?.shortName, node.num.toHex(), String(node.num)]
				.contains { $0?.localizedCaseInsensitiveContains(query) == true }
		}
		.sorted { lhs, rhs in
			let left = lhs.user?.localLongName ?? lhs.num.toHex()
			let right = rhs.user?.localLongName ?? rhs.num.toHex()
			return left.localizedStandardCompare(right) == .orderedAscending
		}
	}

	var body: some View {
		let results = matches
		List {
			if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
				selectionButton(Int64(UInt32.max)) {
					Label("Everyone on channel", systemImage: "person.3.fill")
				}
			}
			contacts(results.filter(\.favorite), title: "Favorites")
			contacts(results.filter { !$0.favorite }, title: "Nodes")
		}
		.overlay {
			if results.isEmpty && !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
				ContentUnavailableView.search(text: searchText)
			}
		}
		.navigationTitle("Recipient")
		.navigationBarTitleDisplayMode(.inline)
		.searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Find a contact")
	}

	@ViewBuilder
	private func contacts(_ contacts: [NodeInfoEntity], title: LocalizedStringKey) -> some View {
		if !contacts.isEmpty {
			Section(title) {
				ForEach(contacts, id: \.num) { node in
					selectionButton(node.num) {
						CircleText(text: node.user?.shortName ?? "?", color: Color(UIColor(hex: UInt32(node.num))))
						VStack(alignment: .leading) {
							Text(node.user?.displayLongName ?? String(localized: "Unknown"))
								.font(.headline)
							Text(node.num.toHex())
								.font(.footnote)
								.foregroundStyle(.secondary)
						}
						if node.favorite {
							Image(systemName: "star.fill")
								.foregroundStyle(.yellow)
								.accessibilityLabel("Favorite")
						}
					}
					.frame(minHeight: 62)
				}
			}
		}
	}

	private func selectionButton(_ number: Int64, @ViewBuilder label: () -> some View) -> some View {
		Button {
			destination = number
			dismiss()
		} label: {
			HStack {
				label()
				Spacer()
				if destination == number {
					Image(systemName: "checkmark")
						.foregroundStyle(Color.accentColor)
						.accessibilityHidden(true)
				}
			}
			.contentShape(Rectangle())
		}
		.buttonStyle(.plain)
		.accessibilityAddTraits(destination == number ? .isSelected : [])
	}
}
