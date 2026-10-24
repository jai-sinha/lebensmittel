//
//  StatusBannerView.swift
//  lebensmittel
//
//  Created by Jai Sinha on 05/04/26.
//

import SwiftUI

struct StatusIconView: View {
	private var kind: StatusBannerKind? {
		if !ConnectivityMonitor.shared.isOnline { return .offline }
		if SyncEngine.shared.isSyncing { return .syncing }
		if SyncEngine.shared.syncError != nil { return .syncFailed }
		if !SocketService.shared.isConnectedForSync { return .connecting }
		return nil
	}

	var body: some View {
		if let kind {
			Image(systemName: kind.systemImage)
				.foregroundStyle(kind.color)
				.accessibilityLabel(kind.accessibilityLabel)
		}
	}
}

enum StatusBannerKind {
	case offline
	case syncing
	case connecting
	case syncFailed

	var systemImage: String {
		switch self {
		case .offline: "wifi.slash"
		case .syncing: "arrow.trianglehead.2.clockwise.rotate.90"
		case .connecting: "wifi.circle"
		case .syncFailed: "exclamationmark.arrow.circlepath"
		}
	}

	var color: Color {
		switch self {
		case .offline: .red
		case .syncing: .yellow
		case .connecting: .blue
		case .syncFailed: .orange
		}
	}

	var accessibilityLabel: String {
		switch self {
		case .offline: "Offline"
		case .syncing: "Syncing"
		case .connecting: "Connecting"
		case .syncFailed: "Changes waiting to sync"
		}
	}
}
