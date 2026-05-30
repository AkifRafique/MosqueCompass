//
//  ContentView.swift
//  mosqueCompassFinder
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MosqueCompassViewModel()
    @AppStorage("showQibla") private var showQibla = true
    @AppStorage("showMosqueAddress") private var showMosqueAddress = false

    var body: some View {
        ZStack {
            Color(red: 0.06, green: 0.07, blue: 0.1)
                .ignoresSafeArea()

            VStack(spacing: 36) {
                Spacer()

                CompassView(
                    heading: viewModel.deviceHeading,
                    relativeBearing: viewModel.relativeBearing,
                    relativeQiblaBearing: viewModel.relativeQiblaBearing,
                    showMosque: viewModel.isReady,
                    showQibla: viewModel.hasQibla && showQibla
                )
                .opacity(viewModel.hasQibla || viewModel.isReady ? 1 : 0.35)

                if let feet = viewModel.distanceFeet {
                    Text("\(feet.formatted()) ft")
                        .font(.system(size: 52, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.25), value: feet)
                } else {
                    Text("—")
                        .font(.system(size: 52, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.25))
                }

                Spacer()

                VStack(spacing: 12) {
                    Toggle("Show Qibla", isOn: $showQibla)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.85))
                        .tint(Color(red: 0.95, green: 0.75, blue: 0.25))

                    Toggle("Show address", isOn: $showMosqueAddress)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.85))
                        .tint(Color(red: 0.25, green: 0.75, blue: 0.5))

                    if showMosqueAddress, let address = viewModel.mosqueAddress {
                        Button(action: viewModel.openInAppleMaps) {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "map.fill")
                                    .font(.body.weight(.semibold))
                                    .foregroundStyle(Color(red: 0.35, green: 0.85, blue: 0.55))
                                    .padding(.top, 2)

                                Text(address)
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.9))
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                Image(systemName: "arrow.up.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.white.opacity(0.45))
                                    .padding(.top, 3)
                            }
                            .padding(14)
                            .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Open mosque in Apple Maps")
                        .accessibilityHint(address)
                    }
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 24)
        }
        .onAppear {
            viewModel.start()
        }
    }
}

#Preview {
    ContentView()
}
