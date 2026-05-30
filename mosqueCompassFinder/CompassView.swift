//
//  CompassView.swift
//  mosqueCompassFinder
//

import SwiftUI

struct CompassView: View {
    let heading: Double
    let relativeBearing: Double
    let relativeQiblaBearing: Double
    let showMosque: Bool
    let showQibla: Bool

    private let size: CGFloat = 280

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(Color.white.opacity(0.15), lineWidth: 2)
                .background(Circle().fill(Color.white.opacity(0.04)))

            CompassRose()
                .rotationEffect(.degrees(-heading))
                .animation(.easeOut(duration: 0.2), value: heading)

            if showQibla {
                QiblaMarker()
                    .rotationEffect(.degrees(relativeQiblaBearing))
                    .animation(.easeOut(duration: 0.2), value: relativeQiblaBearing)
            }

            if showMosque {
                MosqueArrow()
                    .rotationEffect(.degrees(relativeBearing))
                    .animation(.easeOut(duration: 0.2), value: relativeBearing)
            }
        }
        .frame(width: size, height: size)
    }
}

private struct CompassRose: View {
    var body: some View {
        ZStack {
            ForEach(0..<72, id: \.self) { index in
                let isMajor = index % 9 == 0
                Rectangle()
                    .fill(Color.white.opacity(isMajor ? 0.55 : 0.2))
                    .frame(width: isMajor ? 2 : 1, height: isMajor ? 18 : 10)
                    .offset(y: -120)
                    .rotationEffect(.degrees(Double(index) * 5))
            }

            Text("N")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
                .offset(y: -92)
        }
    }
}

private struct QiblaMarker: View {
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.98, green: 0.82, blue: 0.35),
                            Color(red: 0.85, green: 0.62, blue: 0.15)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(red: 0.95, green: 0.75, blue: 0.2).opacity(0.35), radius: 6)

            Text("Qibla")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(Color(red: 0.95, green: 0.78, blue: 0.35))
        }
        .offset(y: -78)
    }
}

private struct MosqueArrow: View {
    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "location.north.fill")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 0.35, green: 0.85, blue: 0.55), Color(red: 0.15, green: 0.65, blue: 0.4)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(red: 0.2, green: 0.8, blue: 0.5).opacity(0.45), radius: 8)
        }
        .offset(y: -52)
    }
}
