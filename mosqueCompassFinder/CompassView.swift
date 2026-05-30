//
//  CompassView.swift
//  mosqueCompassFinder
//

import SwiftUI

struct CompassView: View {
    let heading: Double
    let relativeBearing: Double

    private let size: CGFloat = 280

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(Color.white.opacity(0.15), lineWidth: 2)
                .background(Circle().fill(Color.white.opacity(0.04)))

            CompassRose()
                .rotationEffect(.degrees(-heading))
                .animation(.easeOut(duration: 0.2), value: heading)

            MosqueArrow()
                .rotationEffect(.degrees(relativeBearing))
                .animation(.easeOut(duration: 0.2), value: relativeBearing)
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
