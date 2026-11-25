//
//  StatusBannerView.swift
//  lebensmittel
//
//  Created by Jai Sinha on 05/04/26.
//

import SwiftUI
import Observation

struct StatusIconView: View {
	@State private var status: StatusIcon?

	var body: some View {
		Group {
			if let status {
				Image(systemName: status.systemImage)
					.foregroundStyle(status.color)
					.accessibilityLabel(status.accessibilityLabel)
			}
		}
		.task {
			status = StatusIcon.current
			while !Task.isCancelled {
				// use this to force redraws when this value changes
				await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
					withObservationTracking {
						_ = StatusIcon.current
					} onChange: {
						continuation.resume()
					}
				}
				let next = StatusIcon.current
				if next != status {
					status = next
				}
			}
		}
	}
}

enum StatusIcon: Equatable {
	case offline
	case syncing
	case connecting
	case syncFailed

	static var current: StatusIcon? {
		let online = ConnectivityMonitor.shared.isOnline
		let connected = SocketService.shared.isConnectedForSync
		let syncing = SyncEngine.shared.isSyncing
		let hasError = SyncEngine.shared.syncError != nil

		switch (online, connected, syncing, hasError) {
		case (false, _, _, _):
			return .offline
		case (true, _, true, _):
			return .syncing
		case (true, _, _, true):
			return .syncFailed
		case (true, false, _, _):
			return .connecting
		default:
			return nil
		}
	}

	private var details: (systemImage: String, color: Color, accessibilityLabel: String) {
		switch self {
		case .offline: ("wifi.slash", .red, "Offline")
		case .syncing: ("arrow.trianglehead.2.clockwise.rotate.90", .yellow, "Syncing")
		case .connecting: ("wifi.circle", .blue, "Connecting")
		case .syncFailed: ("exclamationmark.arrow.circlepath", .orange, "Changes waiting to sync")
		}
	}

	var systemImage: String { details.systemImage }
	var color: Color { details.color }
	var accessibilityLabel: String { details.accessibilityLabel }
}
