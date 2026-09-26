import SwiftUI
import AVFoundation
import UIKit

struct ContentView: View {

    @State private var isHeads = true
    @State private var isFlipping = false
    @State private var rotation: Double = 0
    @State private var soundPlayer: AVAudioPlayer?
    @State private var presentedSheet: CoinSheet?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("selectedCoinBackground") private var selectedBackground = CoinBackground.walnut.rawValue
    @AppStorage("soundEffectsEnabled") private var soundEffectsEnabled = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true

    var body: some View {
        ZStack {
            // Fill the display edge to edge, including the status bar and home indicator areas.
            CoinBackgroundView(selection: selectedBackground)
                .ignoresSafeArea()

            GeometryReader { geometry in

                let screenWidth = geometry.size.width
                let screenHeight = geometry.size.height

                // Responsive sizes for real iPhone screens
                let horizontalPadding = min(screenWidth * 0.065, 28)
                let coinSize = min(
                    screenWidth * 0.62,
                    screenHeight * 0.34,
                    270
                )

                VStack(spacing: 0) {

                    // MARK: Header
                    HStack {

                        CircleButton(
                            systemName: "photo.on.rectangle.angled",
                            accessibilityLabel: "Choose background"
                        ) {
                            presentedSheet = .backgrounds
                        }

                        Spacer()

                        Text("GEETANSH COIN")
                            .font(
                                .system(
                                    size: min(screenWidth * 0.065, 27),
                                    weight: .bold,
                                    design: .serif
                                )
                            )
                            .tracking(min(screenWidth * 0.008, 3))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(red: 1.0, green: 0.87, blue: 0.52),
                                        Color(red: 0.78, green: 0.55, blue: 0.20)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.65)

                        Spacer()

                        CircleButton(
                            systemName: "gearshape.fill",
                            accessibilityLabel: "Settings"
                        ) {
                            presentedSheet = .settings
                        }
                    }
                    .padding(.horizontal, horizontalPadding)
                    .padding(.top, 10)

                    // Decorative divider
                    HStack(spacing: 10) {
                        Rectangle()
                            .fill(Color(red: 0.70, green: 0.51, blue: 0.22))
                            .frame(height: 1)

                        Image(systemName: "diamond.fill")
                            .font(.system(size: 7))
                            .foregroundStyle(
                                Color(red: 0.84, green: 0.65, blue: 0.30)
                            )

                        Rectangle()
                            .fill(Color(red: 0.70, green: 0.51, blue: 0.22))
                            .frame(height: 1)
                    }
                    .frame(maxWidth: min(screenWidth * 0.55, 220))
                    .padding(.top, 12)

                    Spacer(minLength: 10)

                    // MARK: Coin
                    CoinView(
                        isHeads: isHeads,
                        rotation: rotation,
                        coinSize: coinSize
                    )
                    .contentShape(Circle())
                    .onTapGesture {
                        flipCoin()
                    }

                    // Instruction
                    Text(isFlipping ? "FLIPPING..." : "TAP THE COIN TO FLIP")
                        .font(
                            .system(
                                size: min(screenWidth * 0.035, 14),
                                weight: .semibold,
                                design: .serif
                            )
                        )
                        .tracking(min(screenWidth * 0.0065, 2.6))
                        .foregroundStyle(
                            Color(red: 1.0, green: 0.84, blue: 0.43)
                        )
                        .padding(.top, 10)
                        .animation(.easeInOut(duration: 0.15), value: isFlipping)

                    Spacer(minLength: 12)

                    // MARK: Result Panel
                    VStack(spacing: 7) {

                        HStack(spacing: 12) {

                            Rectangle()
                                .fill(Color(red: 0.55, green: 0.42, blue: 0.20))
                                .frame(width: 42, height: 1)

                            Text("RESULT")
                                .font(
                                    .system(
                                        size: 11,
                                        weight: .medium,
                                        design: .serif
                                    )
                                )
                                .tracking(3.5)
                                .foregroundStyle(.white.opacity(0.65))

                            Rectangle()
                                .fill(Color(red: 0.55, green: 0.42, blue: 0.20))
                                .frame(width: 42, height: 1)
                        }

                        Text(isHeads ? "HEADS" : "TAILS")
                            .font(
                                .system(
                                    size: min(screenWidth * 0.095, 39),
                                    weight: .bold,
                                    design: .serif
                                )
                            )
                            .tracking(3)
                            .foregroundStyle(
                                Color(red: 1.0, green: 0.83, blue: 0.38)
                            )
                            .contentTransition(.opacity)
                            .animation(
                                .spring(response: 0.32, dampingFraction: 0.82),
                                value: isHeads
                            )
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.black.opacity(0.42))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                Color(red: 0.78, green: 0.58, blue: 0.22)
                                    .opacity(0.9),
                                lineWidth: 1
                            )
                    )
                    .shadow(
                        color: .black.opacity(0.45),
                        radius: 18,
                        y: 9
                    )
                    .padding(.horizontal, horizontalPadding)

                    // Bottom text
                    Text("ONE FLIP. ONE ANSWER.")
                        .font(
                            .system(
                                size: 9,
                                weight: .medium,
                                design: .serif
                            )
                        )
                        .tracking(3)
                        .foregroundStyle(.white.opacity(0.35))
                        .padding(.top, 16)
                        .padding(.bottom, 10)
                }
            }
        }
        .sheet(item: $presentedSheet) { sheet in
            switch sheet {
            case .settings:
                SettingsView(
                    soundEffectsEnabled: $soundEffectsEnabled,
                    hapticsEnabled: $hapticsEnabled
                )
                .presentationDetents([.height(330)])
                .presentationDragIndicator(.visible)
                .preferredColorScheme(.dark)
            case .backgrounds:
                BackgroundChooserView(selection: $selectedBackground)
                    .presentationDetents([.height(490)])
                    .presentationDragIndicator(.visible)
                    .preferredColorScheme(.dark)
            }
        }
    }

    // MARK: Coin Flip

    private func flipCoin() {
        guard !isFlipping else { return }

        let newResult = Bool.random()
        let currentSide = isHeads
        let duration: Double = reduceMotion ? 0.55 : 1.35
        let turnCount = reduceMotion
            ? (newResult == currentSide ? 360.0 : 540.0)
            : (newResult == currentSide ? 720.0 : 900.0)
        let targetAngle = rotation + turnCount

        isFlipping = true

        if soundEffectsEnabled {
            playSound(named: "CoinSpin")
        }

        // Three soft ticks taper into one clear landing pulse.
        if hapticsEnabled {
            scheduleSpinHaptics(duration: duration)
        }

        withAnimation(
            .timingCurve(0.18, 0.72, 0.22, 1.0, duration: duration)
        ) {
            rotation = targetAngle
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            isHeads = newResult
            isFlipping = false

            if soundEffectsEnabled {
                playSound(named: "WoodLanding")
            }
            if hapticsEnabled {
                playHaptic(style: .medium, intensity: 0.72)
            }

            // Normalize the angle after the animation without a visible jump.
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) {
                rotation = newResult ? 0 : 180
            }
        }
    }

    private func scheduleSpinHaptics(duration: Double) {
        let tickTimes = [0.24, 0.52, 0.79].map { $0 * duration }
        for delay in tickTimes {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                guard isFlipping, hapticsEnabled else { return }
                playHaptic(style: .light, intensity: 0.3)
            }
        }
    }

    private func playHaptic(style: UIImpactFeedbackGenerator.FeedbackStyle, intensity: CGFloat) {
        let feedback = UIImpactFeedbackGenerator(style: style)
        feedback.prepare()
        feedback.impactOccurred(intensity: intensity)
    }

    private func playSound(named name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else {
            return
        }

        do {
            soundPlayer = try AVAudioPlayer(contentsOf: url)
            soundPlayer?.prepareToPlay()
            soundPlayer?.play()
        } catch {
            // Keep the coin flip working if audio playback is unavailable.
        }
    }
}


private enum CoinSheet: String, Identifiable {
    case settings
    case backgrounds

    var id: String { rawValue }
}

private enum CoinBackground: String, CaseIterable, Identifiable {
    case walnut
    case marble
    case emerald
    case seaside
    case ocean
    case sunset

    var id: String { rawValue }

    var title: String {
        switch self {
        case .walnut:
            return "Walnut"
        case .marble:
            return "Midnight Marble"
        case .emerald:
            return "Emerald Velvet"
        case .seaside:
            return "Seaside Planks"
        case .ocean:
            return "Deep Ocean"
        case .sunset:
            return "Sunset Coast"
        }
    }

    var assetName: String? {
        switch self {
        case .walnut:
            return "CoinWalnut"
        case .marble:
            return "CoinMarble"
        case .emerald:
            return "CoinEmerald"
        case .seaside, .ocean, .sunset:
            return nil
        }
    }
}

private struct CoinBackgroundView: View {

    let selection: String

    var body: some View {
        GeometryReader { geometry in
            Group {
                if let background = CoinBackground(rawValue: selection),
                   let assetName = background.assetName {
                    Image(assetName)
                        .resizable()
                        .scaledToFill()
                } else if let background = CoinBackground(rawValue: selection) {
                    ThemeBackgroundArtwork(theme: background)
                } else {
                    WoodenBackground()
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
            .animation(.easeInOut(duration: 0.25), value: selection)
        }
    }
}

private struct ThemeBackgroundArtwork: View {

    let theme: CoinBackground

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                switch theme {
                case .seaside:
                    plankBackground(
                        colors: [
                            Color(red: 0.04, green: 0.43, blue: 0.61),
                            Color(red: 0.12, green: 0.68, blue: 0.78),
                            Color(red: 0.08, green: 0.56, blue: 0.72)
                        ],
                        grain: Color.white.opacity(0.16),
                        seam: Color(red: 0.02, green: 0.24, blue: 0.39).opacity(0.55),
                        size: geometry.size
                    )
                case .sunset:
                    plankBackground(
                        colors: [
                            Color(red: 0.46, green: 0.19, blue: 0.17),
                            Color(red: 0.76, green: 0.38, blue: 0.26),
                            Color(red: 0.65, green: 0.28, blue: 0.22)
                        ],
                        grain: Color(red: 1.0, green: 0.76, blue: 0.53).opacity(0.15),
                        seam: Color(red: 0.24, green: 0.10, blue: 0.11).opacity(0.55),
                        size: geometry.size
                    )
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 1.0, green: 0.69, blue: 0.36).opacity(0.65), .clear],
                                center: .center,
                                startRadius: 4,
                                endRadius: geometry.size.width * 0.58
                            )
                        )
                        .frame(width: geometry.size.width * 1.1)
                        .offset(y: -geometry.size.height * 0.12)
                        .allowsHitTesting(false)
                case .ocean:
                    oceanBackground(size: geometry.size)
                case .walnut, .marble, .emerald:
                    WoodenBackground()
                }

                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.40), location: 0),
                        .init(color: .clear, location: 0.22),
                        .init(color: .clear, location: 0.76),
                        .init(color: .black.opacity(0.40), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                ThemeEdgeDecorations(theme: theme)
                    .padding(.horizontal, 8)
                    .padding(.vertical, geometry.size.height * 0.10)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
    }

    private func plankBackground(
        colors: [Color],
        grain: Color,
        seam: Color,
        size: CGSize
    ) -> some View {
        ZStack {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            HStack(spacing: 3) {
                ForEach(0..<5, id: \.self) { index in
                    Rectangle()
                        .fill(colors[index % colors.count].opacity(index.isMultiple(of: 2) ? 0.27 : 0.08))
                }
            }

            Canvas { context, canvasSize in
                for index in 0...5 {
                    let x = canvasSize.width * CGFloat(index) / 5
                    var seamPath = Path()
                    seamPath.move(to: CGPoint(x: x, y: 0))
                    seamPath.addLine(to: CGPoint(x: x, y: canvasSize.height))
                    context.stroke(seamPath, with: .color(seam), lineWidth: index == 0 || index == 5 ? 1 : 2)
                }

                for index in 0..<18 {
                    let x = canvasSize.width * CGFloat((index * 37) % 97) / 100
                    var grainPath = Path()
                    grainPath.move(to: CGPoint(x: x, y: 0))
                    grainPath.addCurve(
                        to: CGPoint(x: x + CGFloat(sin(Double(index))) * 11, y: canvasSize.height),
                        control1: CGPoint(x: x + 12, y: canvasSize.height * 0.32),
                        control2: CGPoint(x: x - 10, y: canvasSize.height * 0.68)
                    )
                    context.stroke(grainPath, with: .color(grain), lineWidth: 1)
                }
            }

            RadialGradient(
                colors: [.clear, .black.opacity(0.22)],
                center: .center,
                startRadius: size.width * 0.18,
                endRadius: size.width * 0.78
            )
        }
    }

    private func oceanBackground(size: CGSize) -> some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.01, green: 0.18, blue: 0.36),
                    Color(red: 0.01, green: 0.38, blue: 0.53),
                    Color(red: 0.01, green: 0.12, blue: 0.30)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            Canvas { context, canvasSize in
                for index in 0..<7 {
                    let centerX = canvasSize.width * CGFloat(index + 1) / 8
                    let spread = canvasSize.width * 0.08
                    var lightRay = Path()
                    lightRay.move(to: CGPoint(x: centerX - spread * 0.12, y: 0))
                    lightRay.addLine(to: CGPoint(x: centerX + spread, y: canvasSize.height * 0.72))
                    lightRay.addLine(to: CGPoint(x: centerX - spread, y: canvasSize.height * 0.72))
                    lightRay.closeSubpath()
                    context.fill(lightRay, with: .color(Color.cyan.opacity(0.035)))
                }

                for index in 0..<48 {
                    let side = index.isMultiple(of: 2) ? 0.06 : 0.94
                    let x = canvasSize.width * CGFloat(side + sin(Double(index) * 1.7) * 0.035)
                    let y = canvasSize.height * CGFloat((index * 23) % 100) / 100
                    let diameter = CGFloat((index % 4) + 2)
                    let bubble = Path(ellipseIn: CGRect(x: x, y: y, width: diameter, height: diameter))
                    context.stroke(bubble, with: .color(.white.opacity(0.25)), lineWidth: 1)
                }
            }

            RadialGradient(
                colors: [Color.cyan.opacity(0.15), .clear],
                center: .top,
                startRadius: 0,
                endRadius: size.height * 0.62
            )
        }
    }
}

private struct ThemeEdgeDecorations: View {

    let theme: CoinBackground

    private var symbols: ([String], [String]) {
        switch theme {
        case .seaside:
            return (["sun.max.fill", "fish.fill", "star.fill", "sparkles"], ["star.fill", "water.waves", "fish.fill", "sun.max.fill"])
        case .ocean:
            return (["fish.fill", "drop.fill", "sparkles", "water.waves"], ["sparkles", "fish.fill", "water.waves", "drop.fill"])
        case .sunset:
            return (["sun.max.fill", "leaf.fill", "sparkles", "star.fill"], ["leaf.fill", "star.fill", "sun.max.fill", "leaf.fill"])
        case .walnut, .marble, .emerald:
            return ([], [])
        }
    }

    private var accent: Color {
        switch theme {
        case .seaside: Color(red: 1.0, green: 0.84, blue: 0.51)
        case .ocean: Color(red: 0.50, green: 0.88, blue: 0.98)
        case .sunset: Color(red: 1.0, green: 0.76, blue: 0.52)
        case .walnut, .marble, .emerald: .clear
        }
    }

    var body: some View {
        HStack {
            decorationColumn(symbols.0, alignment: .leading)
            Spacer(minLength: 0)
            decorationColumn(symbols.1, alignment: .trailing)
        }
        .padding(.horizontal, 4)
        .allowsHitTesting(false)
    }

    private func decorationColumn(_ names: [String], alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            ForEach(Array(names.enumerated()), id: \.offset) { index, name in
                Image(systemName: name)
                    .font(.system(size: index.isMultiple(of: 2) ? 30 : 22, weight: .semibold))
                    .foregroundStyle(accent.opacity(index.isMultiple(of: 2) ? 0.72 : 0.48))
                    .shadow(color: .black.opacity(0.30), radius: 7, y: 3)
                if index < names.count - 1 {
                    Spacer(minLength: 10)
                }
            }
        }
        .frame(width: 48)
        .accessibilityHidden(true)
    }
}

private struct BackgroundChooserView: View {

    @Environment(\.dismiss) private var dismiss
    @Binding var selection: String

    var body: some View {
        ZStack {
            WoodenBackground()

            VStack(alignment: .leading, spacing: 22) {
                Text("CHOOSE BACKGROUND")
                    .font(.system(size: 19, weight: .bold, design: .serif))
                    .tracking(2)
                    .foregroundStyle(Color(red: 1.0, green: 0.83, blue: 0.38))

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3),
                    spacing: 14
                ) {
                    ForEach(CoinBackground.allCases) { background in
                        Button {
                            selection = background.rawValue
                            dismiss()
                        } label: {
                            VStack(spacing: 7) {
                                CoinBackgroundView(selection: background.rawValue)
                                    .frame(height: 142)
                                    .clipped()
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                    .overlay(alignment: .topTrailing) {
                                        if selection == background.rawValue {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 20))
                                                .symbolRenderingMode(.palette)
                                                .foregroundStyle(.black, Color(red: 1.0, green: 0.83, blue: 0.38))
                                                .padding(8)
                                        }
                                    }

                                Text(background.title)
                                    .font(.system(size: 11, weight: .semibold, design: .serif))
                                    .foregroundStyle(.white.opacity(0.9))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Use \(background.title) background")
                        .accessibilityAddTraits(selection == background.rawValue ? .isSelected : [])
                    }
                }
                .frame(maxHeight: .infinity)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 20)
            .padding(.top, 26)
            .padding(.bottom, 18)
        }
    }
}


// MARK: - Settings

private struct SettingsView: View {

    @Environment(\.dismiss) private var dismiss
    @Binding var soundEffectsEnabled: Bool
    @Binding var hapticsEnabled: Bool

    var body: some View {
        ZStack {
            WoodenBackground()

            VStack(spacing: 24) {
                HStack {
                    Spacer()

                    Text("SETTINGS")
                        .font(.system(size: 20, weight: .bold, design: .serif))
                        .tracking(3)
                        .foregroundStyle(Color(red: 1.0, green: 0.83, blue: 0.38))

                    Spacer()

                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white.opacity(0.8))
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(Color.white.opacity(0.1)))
                    }
                    .buttonStyle(.plain)
                }

                VStack(spacing: 0) {
                    SettingsToggleRow(
                        title: "Sound Effects",
                        subtitle: "Coin spin and wooden landing",
                        systemImage: "speaker.wave.2.fill",
                        isOn: $soundEffectsEnabled
                    )

                    Rectangle()
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 1)
                        .padding(.leading, 58)

                    SettingsToggleRow(
                        title: "Haptics",
                        subtitle: "Feel the flip and landing",
                        systemImage: "waveform",
                        isOn: $hapticsEnabled
                    )
                }
                .padding(.horizontal, 16)
                .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 20))
                .overlay {
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(red: 0.58, green: 0.42, blue: 0.19).opacity(0.8), lineWidth: 1)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 20)
        }
    }
}

private struct SettingsToggleRow: View {

    let title: String
    let subtitle: String
    let systemImage: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color(red: 1.0, green: 0.83, blue: 0.48))
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .serif))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.58))
            }

            Spacer(minLength: 8)

            Toggle(title, isOn: $isOn)
                .labelsHidden()
                .tint(Color(red: 0.83, green: 0.62, blue: 0.25))
        }
        .padding(.vertical, 17)
    }
}


// MARK: - Coin

struct CoinView: View {

    let isHeads: Bool
    let rotation: Double
    let coinSize: CGFloat

    var body: some View {

        ZStack {

            // Ground shadow
            Ellipse()
                .fill(Color.black.opacity(0.45))
                .frame(
                    width: coinSize * 0.72,
                    height: coinSize * 0.13
                )
                .blur(radius: 12)
                .offset(y: coinSize * 0.54)

            // Coin
            ZStack {

                // Edge
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.48, green: 0.32, blue: 0.12),
                                Color(red: 0.82, green: 0.63, blue: 0.29),
                                Color(red: 0.52, green: 0.35, blue: 0.13)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(
                        width: coinSize,
                        height: coinSize
                    )

                // Reeding around the edge gives the coin a minted, machined rim.
                ForEach(0..<56, id: \.self) { index in
                    Capsule()
                        .fill(Color(red: 0.98, green: 0.79, blue: 0.40).opacity(0.85))
                        .frame(width: coinSize * 0.009, height: coinSize * 0.035)
                        .offset(y: -coinSize * 0.482)
                        .rotationEffect(.degrees(Double(index) * 360 / 56))
                }

                Circle()
                    .stroke(Color(red: 1.0, green: 0.87, blue: 0.54).opacity(0.75), lineWidth: coinSize * 0.008)
                    .frame(width: coinSize * 0.985, height: coinSize * 0.985)

                // Front face
                CoinFace(
                    heads: true,
                    size: coinSize * 0.93
                )
                .opacity(
                    visibleFrontFace ? 1 : 0
                )

                // Back face
                CoinFace(
                    heads: false,
                    size: coinSize * 0.93
                )
                .rotation3DEffect(
                    .degrees(180),
                    axis: (x: 0, y: 1, z: 0)
                )
                .opacity(
                    visibleFrontFace ? 0 : 1
                )
            }
            .rotation3DEffect(
                .degrees(rotation),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.35
            )
            .shadow(
                color: .black.opacity(0.65),
                radius: 18,
                x: 0,
                y: 13
            )
        }
        .frame(
            width: coinSize * 1.1,
            height: coinSize * 1.25
        )
    }

    private var visibleFrontFace: Bool {
        let normalized = rotation.truncatingRemainder(
            dividingBy: 360
        )

        let angle = normalized < 0
            ? normalized + 360
            : normalized

        return angle < 90 || angle > 270
    }
}


// MARK: - Coin Face

struct CoinFace: View {

    let heads: Bool
    let size: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 1.0, green: 0.95, blue: 0.76),
                            Color(red: 0.89, green: 0.76, blue: 0.47),
                            Color(red: 0.70, green: 0.50, blue: 0.22),
                            Color(red: 0.42, green: 0.27, blue: 0.10)
                        ],
                        center: .topLeading,
                        startRadius: 2,
                        endRadius: size * 0.62
                    )
                )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.34), .clear],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: size * 0.78
                    )
                )
                .blendMode(.screen)

            ForEach(0..<36, id: \.self) { index in
                Circle()
                    .fill(Color(red: 0.47, green: 0.32, blue: 0.12).opacity(0.78))
                    .frame(width: size * 0.012, height: size * 0.012)
                    .offset(y: -size * 0.446)
                    .rotationEffect(.degrees(Double(index) * 10))
            }

            Circle()
                .stroke(Color(red: 1.0, green: 0.89, blue: 0.58), lineWidth: size * 0.025)
                .padding(size * 0.035)
            Circle()
                .stroke(Color(red: 0.45, green: 0.32, blue: 0.14), lineWidth: size * 0.008)
                .padding(size * 0.075)
            Circle()
                .stroke(Color(red: 0.98, green: 0.82, blue: 0.47).opacity(0.66), lineWidth: size * 0.006)
                .padding(size * 0.105)

            if heads {
                HeadsDesign(size: size)
            } else {
                TailsDesign(size: size)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}


// MARK: - Heads

struct HeadsDesign: View {
    let size: CGFloat

    var body: some View {
        VStack(spacing: 2) {
            Text("GEETANSH")
                .font(.system(size: size * 0.065, weight: .bold, design: .serif))
                .tracking(size * 0.012)
                .foregroundStyle(Color(red: 0.31, green: 0.22, blue: 0.09))
                .shadow(color: .white.opacity(0.28), radius: 0.4, x: -0.5, y: -0.5)
                .shadow(color: .black.opacity(0.24), radius: 0.6, x: 0.6, y: 0.6)

            Image(systemName: "star.fill")
                .font(.system(size: size * 0.055))
                .foregroundStyle(Color(red: 0.43, green: 0.31, blue: 0.12))

            Text("₹1")
                .font(.system(size: size * 0.26, weight: .bold, design: .serif))
                .foregroundStyle(Color(red: 0.29, green: 0.20, blue: 0.08))
                .shadow(color: .white.opacity(0.34), radius: 0.5, x: -0.8, y: -0.8)
                .shadow(color: .black.opacity(0.25), radius: 0.7, x: 0.8, y: 0.8)

            HStack(spacing: size * 0.035) {
                LaurelSymbol(size: size * 0.15)
                Text("HEADS")
                    .font(.system(size: size * 0.055, weight: .bold, design: .serif))
                    .tracking(size * 0.014)
                    .foregroundStyle(Color(red: 0.31, green: 0.22, blue: 0.09))
                    .shadow(color: .white.opacity(0.28), radius: 0.4, x: -0.5, y: -0.5)
                    .shadow(color: .black.opacity(0.24), radius: 0.6, x: 0.6, y: 0.6)
                LaurelSymbol(size: size * 0.15).scaleEffect(x: -1)
            }
        }
    }
}


// MARK: - Tails

struct TailsDesign: View {

    let size: CGFloat

    var body: some View {

        VStack(spacing: size * 0.025) {

            Text("GEETANSH")
                .font(
                    .system(
                        size: size * 0.065,
                        weight: .bold,
                        design: .serif
                    )
                )
                .tracking(size * 0.012)
                .foregroundStyle(
                    Color(red: 0.31, green: 0.22, blue: 0.09)
                )
                .shadow(color: .white.opacity(0.28), radius: 0.4, x: -0.5, y: -0.5)
                .shadow(color: .black.opacity(0.24), radius: 0.6, x: 0.6, y: 0.6)

            ZStack {

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white.opacity(0.22), Color(red: 0.54, green: 0.38, blue: 0.16).opacity(0.08)],
                            center: .topLeading,
                            startRadius: 0,
                            endRadius: size * 0.36
                        )
                    )

                Circle()
                    .stroke(
                        Color(red: 0.48, green: 0.36, blue: 0.17),
                        lineWidth: size * 0.018
                    )

                Text("G")
                    .font(
                        .system(
                            size: size * 0.25,
                            weight: .bold,
                            design: .serif
                        )
                    )
                    .foregroundStyle(
                        Color(red: 0.29, green: 0.20, blue: 0.08)
                    )
                    .shadow(color: .white.opacity(0.32), radius: 0.5, x: -0.6, y: -0.6)
                    .shadow(color: .black.opacity(0.24), radius: 0.6, x: 0.7, y: 0.7)
            }
            .frame(
                width: size * 0.34,
                height: size * 0.34
            )

            Image(systemName: "star.fill")
                .font(.system(size: size * 0.055))
                .foregroundStyle(
                    Color(red: 0.43, green: 0.31, blue: 0.12)
                )

            Text("TAILS")
                .font(
                    .system(
                        size: size * 0.055,
                        weight: .bold,
                        design: .serif
                    )
                )
                .tracking(size * 0.02)
                .foregroundStyle(
                    Color(red: 0.31, green: 0.22, blue: 0.09)
                )
                .shadow(color: .white.opacity(0.28), radius: 0.4, x: -0.5, y: -0.5)
                .shadow(color: .black.opacity(0.24), radius: 0.6, x: 0.6, y: 0.6)
        }
    }
}


// MARK: - Laurel

struct LaurelSymbol: View {

    let size: CGFloat

    var body: some View {
        ZStack {
            Path { path in
                path.move(to: CGPoint(x: size * 0.18, y: size * 0.88))
                path.addQuadCurve(
                    to: CGPoint(x: size * 0.84, y: size * 0.12),
                    control: CGPoint(x: size * 0.78, y: size * 0.72)
                )
            }
            .stroke(Color(red: 0.38, green: 0.26, blue: 0.10), lineWidth: size * 0.035)

            ForEach(0..<6, id: \.self) { index in
                let progress = CGFloat(index) / 5
                let x = size * (0.18 + progress * 0.62)
                let y = size * (0.88 - progress * 0.76)

                Ellipse()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.69, green: 0.50, blue: 0.21),
                                Color(red: 0.42, green: 0.29, blue: 0.11)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size * 0.25, height: size * 0.13)
                    .rotationEffect(.degrees(-48))
                    .position(x: x, y: y)
            }
        }
        .frame(
            width: size,
            height: size
        )
    }
}


// MARK: - Header Button

struct CircleButton: View {

    let systemName: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {

        Button(action: action) {

            Image(systemName: systemName)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(
                    Color(red: 1.0, green: 0.83, blue: 0.48)
                )
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Color.black.opacity(0.30))
                )
                .overlay(
                    Circle()
                        .stroke(
                            Color(red: 0.42, green: 0.30, blue: 0.14)
                                .opacity(0.8),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}


// MARK: - Wooden Background

struct WoodenBackground: View {

    var body: some View {

        ZStack {

            LinearGradient(
                colors: [
                    Color(red: 0.12, green: 0.055, blue: 0.025),
                    Color(red: 0.30, green: 0.14, blue: 0.065),
                    Color(red: 0.20, green: 0.085, blue: 0.035),
                    Color(red: 0.32, green: 0.16, blue: 0.075)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Warm central light
            RadialGradient(
                colors: [
                    Color(red: 0.55, green: 0.30, blue: 0.10)
                        .opacity(0.30),
                    Color.clear
                ],
                center: .center,
                startRadius: 20,
                endRadius: 500
            )

            // Dark edges
            RadialGradient(
                colors: [
                    Color.clear,
                    Color.black.opacity(0.62)
                ],
                center: .center,
                startRadius: 150,
                endRadius: 500
            )
        }
    }
}


// MARK: - Preview

#Preview {
    ContentView()
}
