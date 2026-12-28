import UIKit

enum ObsidianTheme {
    static let pageBackground = UIColor(red: 11.0 / 255.0, green: 13.0 / 255.0, blue: 18.0 / 255.0, alpha: 1.0)
    static let cardBackground = UIColor(red: 21.0 / 255.0, green: 25.0 / 255.0, blue: 34.0 / 255.0, alpha: 1.0)
    static let stageTop = UIColor(red: 23.0 / 255.0, green: 29.0 / 255.0, blue: 41.0 / 255.0, alpha: 1.0)
    static let stageBottom = UIColor(red: 15.0 / 255.0, green: 19.0 / 255.0, blue: 27.0 / 255.0, alpha: 1.0)
    static let accentBlue = UIColor(red: 10.0 / 255.0, green: 132.0 / 255.0, blue: 255.0 / 255.0, alpha: 1.0)
    static let accentBlueSoft = UIColor(red: 102.0 / 255.0, green: 178.0 / 255.0, blue: 255.0 / 255.0, alpha: 1.0)
    static let runningGreen = UIColor(red: 52.0 / 255.0, green: 199.0 / 255.0, blue: 89.0 / 255.0, alpha: 1.0)
    static let warningAmber = UIColor(red: 255.0 / 255.0, green: 159.0 / 255.0, blue: 10.0 / 255.0, alpha: 1.0)
    static let warningYellow = UIColor(red: 255.0 / 255.0, green: 214.0 / 255.0, blue: 10.0 / 255.0, alpha: 1.0)
    static let stopRed = UIColor(red: 255.0 / 255.0, green: 59.0 / 255.0, blue: 48.0 / 255.0, alpha: 1.0)
    static let cardBorder = UIColor.white.withAlphaComponent(0.08)
    static let hairline = UIColor.white.withAlphaComponent(0.06)
    static let textPrimary = UIColor.white
    static let textSecondary = UIColor(red: 235.0 / 255.0, green: 235.0 / 255.0, blue: 245.0 / 255.0, alpha: 0.68)
    static let textMuted = UIColor(red: 235.0 / 255.0, green: 235.0 / 255.0, blue: 245.0 / 255.0, alpha: 0.56)
}

struct GarageSlot: Codable, Equatable {
    let id: UUID
    var outputRawValue: Int
    var wifiSSID: String

    init(id: UUID = UUID(), outputRawValue: Int, wifiSSID: String) {
        self.id = id
        self.outputRawValue = outputRawValue
        self.wifiSSID = wifiSSID
    }
}

enum GarageStore {
    static let maxSlots = 5
    private static let slotsKey = "burgerPlayGarageSlotsV2"
    private static let activeIDKey = "burgerPlayActiveGarageSlotID"

    static func defaultSlots() -> [GarageSlot] {
        []
    }

    static func load() -> [GarageSlot] {
        guard let data = UserDefaults.standard.data(forKey: slotsKey),
              let decoded = try? JSONDecoder().decode([GarageSlot].self, from: data) else {
            return defaultSlots()
        }
        return Array(decoded.prefix(maxSlots))
    }

    static func save(_ slots: [GarageSlot]) {
        let clamped = Array(slots.prefix(maxSlots))
        if let data = try? JSONEncoder().encode(clamped) {
            UserDefaults.standard.set(data, forKey: slotsKey)
        }
    }

    static func loadActiveSlotID() -> UUID? {
        UserDefaults.standard.string(forKey: activeIDKey).flatMap(UUID.init(uuidString:))
    }

    static func saveActiveSlotID(_ id: UUID?) {
        if let id {
            UserDefaults.standard.set(id.uuidString, forKey: activeIDKey)
        } else {
            UserDefaults.standard.removeObject(forKey: activeIDKey)
        }
    }
}

enum GarageThumbnails {
    private static var cache: [String: UIImage] = [:]

    static func listThumbnail(named assetName: String?, fallbackSymbol: String) -> UIImage? {
        let key = assetName ?? "sym:\(fallbackSymbol)"
        if let cached = cache[key] { return cached }
        let targetSize = CGSize(width: 48, height: 32)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let image = renderer.image { _ in
            if let assetName, let asset = UIImage(named: assetName), asset.size.width > 0, asset.size.height > 0 {
                let scale = min(targetSize.width / asset.size.width, targetSize.height / asset.size.height)
                let drawSize = CGSize(width: asset.size.width * scale, height: asset.size.height * scale)
                let origin = CGPoint(x: (targetSize.width - drawSize.width) * 0.5, y: (targetSize.height - drawSize.height) * 0.5)
                asset.draw(in: CGRect(origin: origin, size: drawSize))
            } else {
                ObsidianTheme.accentBlue.withAlphaComponent(0.16).setFill()
                UIBezierPath(roundedRect: CGRect(origin: .zero, size: targetSize), cornerRadius: 8).fill()
                let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
                if let symbol = UIImage(systemName: fallbackSymbol, withConfiguration: config)?
                    .withTintColor(ObsidianTheme.accentBlueSoft, renderingMode: .alwaysOriginal) {
                    let s = symbol.size
                    let origin = CGPoint(x: (targetSize.width - s.width) * 0.5, y: (targetSize.height - s.height) * 0.5)
                    symbol.draw(in: CGRect(origin: origin, size: s))
                }
            }
        }
        cache[key] = image
        return image
    }
}

struct GarageShowroomModel {
    let tag: String
    let name: String
    let imageName: String?
    let fallbackSymbol: String
    let stageSpec: String
    let shortWiFi: String
    let fullWiFi: String
    let canvasSpec: String
    let protocolSpec: String
    let tip: String
    let versionText: String
    let qualityBadgeText: String?
    let dotCount: Int
    let activeDotIndex: Int?
}

final class GarageShowroomStageView: UIView {
    /// Called with `-1` when swiping/tapping previous bike, `+1` when next bike.
    var onSwipeSwitch: ((Int) -> Void)?

    private let backgroundGradient = CAGradientLayer()
    private let ambientGlow = CAGradientLayer()
    private let floorGlow = CAGradientLayer()
    private let stageContainer = UIView()
    private var stageHeightConstraint: NSLayoutConstraint!
    private var contentTopConstraint: NSLayoutConstraint!
    private var contentBottomConstraint: NSLayoutConstraint!
    private let tagLabel = UILabel()
    private let nameLabel = UILabel()
    private let qualityPill = UIView()
    private let qualityLabel = UILabel()
    private let versionLabel = UILabel()
    private let bikeImageView = UIImageView()
    private let prevButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let specLabel = UILabel()
    private let dotsStack = UIStackView()
    private var dotViews: [UIView] = []
    private var dotWidthConstraints: [NSLayoutConstraint] = []
    private let wifiLabel = UILabel()
    private var currentImageKey: String?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        clipsToBounds = true

        backgroundGradient.colors = [ObsidianTheme.stageTop.cgColor, ObsidianTheme.stageBottom.cgColor]
        backgroundGradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        backgroundGradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        layer.addSublayer(backgroundGradient)

        ambientGlow.type = .radial
        ambientGlow.colors = [
            ObsidianTheme.accentBlue.withAlphaComponent(0.24).cgColor,
            ObsidianTheme.accentBlue.withAlphaComponent(0.0).cgColor
        ]
        ambientGlow.startPoint = CGPoint(x: 0.5, y: 0.62)
        ambientGlow.endPoint = CGPoint(x: 1.05, y: 1.15)
        layer.addSublayer(ambientGlow)

        tagLabel.font = .systemFont(ofSize: 12, weight: .semibold)
        tagLabel.textColor = ObsidianTheme.accentBlue

        nameLabel.font = .systemFont(ofSize: 22, weight: .bold)
        nameLabel.textColor = ObsidianTheme.textPrimary
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.72

        let titleColumn = UIStackView(arrangedSubviews: [tagLabel, nameLabel])
        titleColumn.axis = .vertical
        titleColumn.spacing = 2

        qualityLabel.font = .monospacedSystemFont(ofSize: 11.5, weight: .medium)
        qualityLabel.textColor = ObsidianTheme.accentBlueSoft
        qualityLabel.textAlignment = .center
        qualityLabel.setContentHuggingPriority(.required, for: .horizontal)
        qualityLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        qualityPill.backgroundColor = ObsidianTheme.accentBlue.withAlphaComponent(0.16)
        qualityPill.layer.cornerRadius = 11
        qualityPill.layer.cornerCurve = .continuous
        qualityLabel.translatesAutoresizingMaskIntoConstraints = false
        qualityPill.addSubview(qualityLabel)
        NSLayoutConstraint.activate([
            qualityLabel.topAnchor.constraint(equalTo: qualityPill.topAnchor, constant: 4),
            qualityLabel.bottomAnchor.constraint(equalTo: qualityPill.bottomAnchor, constant: -4),
            qualityLabel.leadingAnchor.constraint(equalTo: qualityPill.leadingAnchor, constant: 8),
            qualityLabel.trailingAnchor.constraint(equalTo: qualityPill.trailingAnchor, constant: -8)
        ])
        qualityPill.setContentHuggingPriority(.required, for: .horizontal)
        qualityPill.setContentCompressionResistancePriority(.required, for: .horizontal)

        versionLabel.font = .monospacedSystemFont(ofSize: 11.5, weight: .medium)
        versionLabel.textColor = ObsidianTheme.textSecondary
        versionLabel.textAlignment = .center
        versionLabel.setContentHuggingPriority(.required, for: .horizontal)
        versionLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        let versionPill = UIView()
        versionPill.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        versionPill.layer.cornerRadius = 11
        versionPill.layer.cornerCurve = .continuous
        versionLabel.translatesAutoresizingMaskIntoConstraints = false
        versionPill.addSubview(versionLabel)
        NSLayoutConstraint.activate([
            versionLabel.topAnchor.constraint(equalTo: versionPill.topAnchor, constant: 4),
            versionLabel.bottomAnchor.constraint(equalTo: versionPill.bottomAnchor, constant: -4),
            versionLabel.leadingAnchor.constraint(equalTo: versionPill.leadingAnchor, constant: 9),
            versionLabel.trailingAnchor.constraint(equalTo: versionPill.trailingAnchor, constant: -9)
        ])
        versionPill.setContentHuggingPriority(.required, for: .horizontal)
        versionPill.setContentCompressionResistancePriority(.required, for: .horizontal)

        let pillsRow = UIStackView(arrangedSubviews: [qualityPill, versionPill])
        pillsRow.axis = .horizontal
        pillsRow.alignment = .center
        pillsRow.spacing = 6
        pillsRow.setContentHuggingPriority(.required, for: .horizontal)
        pillsRow.setContentCompressionResistancePriority(.required, for: .horizontal)

        let headerRow = UIStackView(arrangedSubviews: [titleColumn, pillsRow])
        headerRow.axis = .horizontal
        headerRow.alignment = .top
        headerRow.spacing = 8

        // Preserve v1.0.4 clean floorGlow without horizon line or tire shadow upgrade.
        floorGlow.type = .radial
        floorGlow.colors = [
            ObsidianTheme.accentBlue.withAlphaComponent(0.36).cgColor,
            ObsidianTheme.accentBlue.withAlphaComponent(0.0).cgColor
        ]
        floorGlow.startPoint = CGPoint(x: 0.5, y: 0.5)
        floorGlow.endPoint = CGPoint(x: 1.0, y: 1.0)
        stageContainer.layer.addSublayer(floorGlow)
        stageContainer.isUserInteractionEnabled = true

        bikeImageView.contentMode = .scaleAspectFit
        bikeImageView.tintColor = ObsidianTheme.accentBlueSoft
        bikeImageView.translatesAutoresizingMaskIntoConstraints = false
        bikeImageView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        bikeImageView.setContentHuggingPriority(.defaultLow, for: .vertical)
        bikeImageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        bikeImageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        bikeImageView.layer.shadowColor = UIColor.black.cgColor
        bikeImageView.layer.shadowOpacity = 0.52
        bikeImageView.layer.shadowRadius = 14
        bikeImageView.layer.shadowOffset = CGSize(width: 0, height: 10)
        stageContainer.addSubview(bikeImageView)

        configureArrow(prevButton, symbol: "chevron.left", direction: -1)
        configureArrow(nextButton, symbol: "chevron.right", direction: 1)
        stageContainer.addSubview(prevButton)
        stageContainer.addSubview(nextButton)

        stageHeightConstraint = stageContainer.heightAnchor.constraint(equalToConstant: 170)
        NSLayoutConstraint.activate([
            stageHeightConstraint,
            bikeImageView.topAnchor.constraint(equalTo: stageContainer.topAnchor, constant: 4),
            bikeImageView.bottomAnchor.constraint(equalTo: stageContainer.bottomAnchor, constant: -4),
            bikeImageView.leadingAnchor.constraint(equalTo: stageContainer.leadingAnchor, constant: 20),
            bikeImageView.trailingAnchor.constraint(equalTo: stageContainer.trailingAnchor, constant: -20),
            prevButton.leadingAnchor.constraint(equalTo: stageContainer.leadingAnchor),
            prevButton.centerYAnchor.constraint(equalTo: stageContainer.centerYAnchor),
            prevButton.widthAnchor.constraint(equalToConstant: 28),
            prevButton.heightAnchor.constraint(equalToConstant: 28),
            nextButton.trailingAnchor.constraint(equalTo: stageContainer.trailingAnchor),
            nextButton.centerYAnchor.constraint(equalTo: stageContainer.centerYAnchor),
            nextButton.widthAnchor.constraint(equalToConstant: 28),
            nextButton.heightAnchor.constraint(equalToConstant: 28)
        ])

        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeLeft.direction = .left
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeRight.direction = .right
        stageContainer.addGestureRecognizer(swipeLeft)
        stageContainer.addGestureRecognizer(swipeRight)

        specLabel.font = .systemFont(ofSize: 12, weight: .regular)
        specLabel.textColor = ObsidianTheme.textSecondary
        specLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        dotsStack.axis = .horizontal
        dotsStack.alignment = .center
        dotsStack.spacing = 5
        dotsStack.setContentHuggingPriority(.required, for: .horizontal)
        dotsStack.setContentCompressionResistancePriority(.required, for: .horizontal)

        wifiLabel.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        wifiLabel.textColor = ObsidianTheme.textPrimary
        wifiLabel.textAlignment = .right
        wifiLabel.setContentHuggingPriority(.required, for: .horizontal)
        wifiLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let footerRow = UIStackView(arrangedSubviews: [specLabel, dotsStack, wifiLabel])
        footerRow.axis = .horizontal
        footerRow.alignment = .center
        footerRow.spacing = 8

        let contentStack = UIStackView(arrangedSubviews: [headerRow, stageContainer, footerRow])
        contentStack.axis = .vertical
        contentStack.spacing = 6
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentStack)
        contentTopConstraint = contentStack.topAnchor.constraint(equalTo: topAnchor, constant: 15)
        contentBottomConstraint = contentStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -11)
        NSLayoutConstraint.activate([
            contentTopConstraint,
            contentBottomConstraint,
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16)
        ])

        let divider = UIView()
        divider.backgroundColor = ObsidianTheme.hairline
        divider.translatesAutoresizingMaskIntoConstraints = false
        addSubview(divider)
        NSLayoutConstraint.activate([
            divider.leadingAnchor.constraint(equalTo: leadingAnchor),
            divider.trailingAnchor.constraint(equalTo: trailingAnchor),
            divider.bottomAnchor.constraint(equalTo: bottomAnchor),
            divider.heightAnchor.constraint(equalToConstant: 1.0 / UIScreen.main.scale)
        ])
    }

    private func configureArrow(_ button: UIButton, symbol: String, direction: Int) {
        button.translatesAutoresizingMaskIntoConstraints = false
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: symbol, withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold))
        config.baseForegroundColor = ObsidianTheme.textSecondary
        config.contentInsets = .zero
        button.configuration = config
        button.backgroundColor = UIColor.white.withAlphaComponent(0.06)
        button.layer.cornerRadius = 14
        button.layer.cornerCurve = .continuous
        button.addAction(UIAction { [weak self] _ in
            self?.onSwipeSwitch?(direction)
        }, for: .touchUpInside)
    }

    @objc private func handleSwipe(_ gesture: UISwipeGestureRecognizer) {
        guard gesture.state == .ended else { return }
        if gesture.direction == .left {
            onSwipeSwitch?(1)
        } else if gesture.direction == .right {
            onSwipeSwitch?(-1)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        backgroundGradient.frame = bounds
        ambientGlow.frame = bounds
        let glowWidth = stageContainer.bounds.width * 0.74
        let glowHeight: CGFloat = 20
        floorGlow.frame = CGRect(
            x: (stageContainer.bounds.width - glowWidth) / 2.0,
            y: stageContainer.bounds.height - glowHeight - 6,
            width: glowWidth,
            height: glowHeight
        )
    }

    func setLandscapeCompact(_ compact: Bool) {
        stageHeightConstraint.constant = compact ? 138 : 170
        contentTopConstraint.constant = compact ? 12 : 15
        contentBottomConstraint.constant = compact ? -10 : -11
    }

    private func rebuildDots(count: Int) {
        dotViews.forEach { $0.removeFromSuperview() }
        dotViews.removeAll()
        dotWidthConstraints.removeAll()
        for _ in 0..<count {
            let dot = UIView()
            dot.layer.cornerRadius = 3
            dot.translatesAutoresizingMaskIntoConstraints = false
            dot.heightAnchor.constraint(equalToConstant: 6).isActive = true
            let wc = dot.widthAnchor.constraint(equalToConstant: 6)
            wc.isActive = true
            dotWidthConstraints.append(wc)
            dotViews.append(dot)
            dotsStack.addArrangedSubview(dot)
        }
    }

    func apply(_ model: GarageShowroomModel, slideDirection: Int = 0) {
        tagLabel.text = model.tag
        nameLabel.text = model.name
        versionLabel.text = model.versionText
        specLabel.text = model.stageSpec
        wifiLabel.text = model.shortWiFi

        if let quality = model.qualityBadgeText {
            qualityLabel.text = quality
            qualityPill.isHidden = false
        } else {
            qualityPill.isHidden = true
        }

        if model.dotCount > 1 {
            dotsStack.isHidden = false
            prevButton.isHidden = false
            nextButton.isHidden = false
            if dotViews.count != model.dotCount {
                rebuildDots(count: model.dotCount)
            }
            for (i, dot) in dotViews.enumerated() {
                let selected = (i == model.activeDotIndex)
                dot.backgroundColor = selected ? ObsidianTheme.accentBlue : UIColor.white.withAlphaComponent(0.28)
                dotWidthConstraints[i].constant = selected ? 13 : 6
            }
            UIView.animate(withDuration: 0.2) { self.dotsStack.layoutIfNeeded() }
        } else {
            dotsStack.isHidden = true
            prevButton.isHidden = true
            nextButton.isHidden = true
        }

        let nextKey = model.imageName ?? "symbol:\(model.fallbackSymbol)"
        guard nextKey != currentImageKey else { return }
        currentImageKey = nextKey

        let nextImage: UIImage?
        if let name = model.imageName, let asset = UIImage(named: name) {
            nextImage = asset
            bikeImageView.preferredSymbolConfiguration = nil
        } else {
            nextImage = UIImage(systemName: model.fallbackSymbol)
            bikeImageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 72, weight: .light)
        }

        if slideDirection != 0, window != nil {
            let offset: CGFloat = slideDirection > 0 ? 34 : -34
            UIView.animate(withDuration: 0.14, delay: 0, options: [.curveEaseIn, .beginFromCurrentState]) {
                self.bikeImageView.alpha = 0
                self.bikeImageView.transform = CGAffineTransform(translationX: -offset, y: 0)
            } completion: { _ in
                self.bikeImageView.image = nextImage
                self.bikeImageView.transform = CGAffineTransform(translationX: offset, y: 0)
                UIView.animate(withDuration: 0.24, delay: 0, usingSpringWithDamping: 0.86, initialSpringVelocity: 0.2, options: [.beginFromCurrentState]) {
                    self.bikeImageView.alpha = 1
                    self.bikeImageView.transform = .identity
                }
            }
        } else if window != nil {
            UIView.transition(with: bikeImageView, duration: 0.2, options: .transitionCrossDissolve) {
                self.bikeImageView.image = nextImage
            }
        } else {
            bikeImageView.image = nextImage
        }
    }
}

final class GarageBikeTileButton: UIControl {
    private let imageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    var isLocked: Bool = false {
        didSet { updateAppearance() }
    }

    override var isSelected: Bool {
        didSet { updateAppearance() }
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.14) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
            }
        }
    }

    init(imageName: String? = nil, fallbackSymbol: String = "scooter", title: String = "", subtitle: String = "") {
        super.init(frame: .zero)
        setup()
        update(imageName: imageName, fallbackSymbol: fallbackSymbol, title: title, subtitle: subtitle, selected: false, enabled: true)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        isAccessibilityElement = true
        accessibilityTraits = .button

        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = ObsidianTheme.accentBlueSoft
        imageView.isUserInteractionEnabled = false
        imageView.setContentHuggingPriority(.defaultLow, for: .horizontal)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        imageView.layer.shadowColor = UIColor.black.cgColor
        imageView.layer.shadowOpacity = 0.45
        imageView.layer.shadowRadius = 6
        imageView.layer.shadowOffset = CGSize(width: 0, height: 4)
        imageView.heightAnchor.constraint(equalToConstant: 42).isActive = true

        titleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.72
        titleLabel.isUserInteractionEnabled = false

        subtitleLabel.font = .monospacedSystemFont(ofSize: 11.5, weight: .regular)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 1
        subtitleLabel.adjustsFontSizeToFitWidth = true
        subtitleLabel.minimumScaleFactor = 0.78
        subtitleLabel.isUserInteractionEnabled = false

        // Keep v1.0.4 clean tile without top-right checkmark badge.
        let stack = UIStackView(arrangedSubviews: [imageView, titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 4
        stack.isUserInteractionEnabled = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 9),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -9),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8)
        ])
    }

    func update(imageName: String?, fallbackSymbol: String, title: String, subtitle: String, selected: Bool, enabled: Bool) {
        if let imageName, let asset = UIImage(named: imageName) {
            imageView.image = asset
            imageView.preferredSymbolConfiguration = nil
        } else {
            imageView.image = UIImage(systemName: fallbackSymbol)
            imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)
        }
        titleLabel.text = title
        subtitleLabel.text = subtitle
        accessibilityLabel = "\(title)，\(subtitle)"
        isSelected = selected
        isLocked = !enabled
        // Keep UIControl enabled so tapping while casting can trigger a non-blocking toast.
        isEnabled = true
    }

    private func updateAppearance() {
        backgroundColor = isSelected ? ObsidianTheme.accentBlue.withAlphaComponent(0.18) : UIColor.white.withAlphaComponent(0.05)
        layer.borderColor = isSelected ? ObsidianTheme.accentBlue.cgColor : ObsidianTheme.cardBorder.cgColor
        layer.borderWidth = isSelected ? 1.5 : 1.0
        titleLabel.textColor = isSelected ? ObsidianTheme.accentBlueSoft : ObsidianTheme.textPrimary
        subtitleLabel.textColor = isSelected ? ObsidianTheme.accentBlueSoft.withAlphaComponent(0.85) : ObsidianTheme.textMuted
        alpha = isLocked ? 0.48 : 1.0
    }
}

final class GarageSwitcherStripView: UIView {
    struct Item {
        let id: UUID
        let imageName: String?
        let fallbackSymbol: String
        let title: String
        let subtitle: String
        let selected: Bool
    }

    var onSelectSlot: ((UUID) -> Void)?
    var onAddVehicle: (() -> Void)?

    private let rootStack = UIStackView()
    private let hintRow = UIStackView()
    private let hintLeftLabel = UILabel()
    private let hintRightLabel = UILabel()
    private let emptyStateButton = UIControl()
    private let gridStack = UIStackView()
    private let scrollView = UIScrollView()
    private let railStack = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        hintLeftLabel.font = .systemFont(ofSize: 11.5, weight: .medium)
        hintLeftLabel.textColor = ObsidianTheme.textMuted
        hintRightLabel.font = .systemFont(ofSize: 11.5, weight: .regular)
        hintRightLabel.textColor = ObsidianTheme.textMuted
        hintRightLabel.text = "左右滑动查看更多 →"
        hintRightLabel.textAlignment = .right

        hintLeftLabel.setContentHuggingPriority(.required, for: .horizontal)
        hintRightLabel.setContentHuggingPriority(.required, for: .horizontal)
        let hintSpacer = UIView()
        hintSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        hintSpacer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        hintRow.axis = .horizontal
        hintRow.alignment = .center
        hintRow.addArrangedSubview(hintLeftLabel)
        hintRow.addArrangedSubview(hintSpacer)
        hintRow.addArrangedSubview(hintRightLabel)

        gridStack.axis = .horizontal
        gridStack.distribution = .fillEqually
        gridStack.spacing = 10

        scrollView.showsHorizontalScrollIndicator = false
        scrollView.alwaysBounceHorizontal = true
        railStack.axis = .horizontal
        railStack.spacing = 8
        railStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(railStack)
        NSLayoutConstraint.activate([
            scrollView.heightAnchor.constraint(greaterThanOrEqualToConstant: 98),
            railStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            railStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            railStack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            railStack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            railStack.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
        ])

        emptyStateButton.backgroundColor = ObsidianTheme.accentBlue.withAlphaComponent(0.10)
        emptyStateButton.layer.cornerRadius = 16
        emptyStateButton.layer.cornerCurve = .continuous
        emptyStateButton.layer.borderWidth = 1
        emptyStateButton.layer.borderColor = ObsidianTheme.accentBlue.withAlphaComponent(0.35).cgColor
        emptyStateButton.isAccessibilityElement = true
        emptyStateButton.accessibilityTraits = .button
        emptyStateButton.accessibilityLabel = "添加车辆到我的车库"
        emptyStateButton.addAction(UIAction { [weak self] _ in
            self?.onAddVehicle?()
        }, for: .touchUpInside)

        let plusView = UIImageView(image: UIImage(systemName: "plus.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 22, weight: .semibold)))
        plusView.tintColor = ObsidianTheme.accentBlue
        plusView.contentMode = .scaleAspectFit
        plusView.isUserInteractionEnabled = false
        let emptyTitle = UILabel()
        emptyTitle.text = "添加车辆到我的车库"
        emptyTitle.font = .systemFont(ofSize: 14, weight: .semibold)
        emptyTitle.textColor = ObsidianTheme.accentBlueSoft
        emptyTitle.textAlignment = .center
        emptyTitle.isUserInteractionEnabled = false
        let emptySubtitle = UILabel()
        emptySubtitle.text = "自定义常用车型与专属 Wi-Fi（最多 \(GarageStore.maxSlots) 台）"
        emptySubtitle.font = .systemFont(ofSize: 11.5, weight: .regular)
        emptySubtitle.textColor = ObsidianTheme.textMuted
        emptySubtitle.textAlignment = .center
        emptySubtitle.numberOfLines = 0
        emptySubtitle.isUserInteractionEnabled = false
        let emptyStack = UIStackView(arrangedSubviews: [plusView, emptyTitle, emptySubtitle])
        emptyStack.axis = .vertical
        emptyStack.alignment = .center
        emptyStack.spacing = 4
        emptyStack.isUserInteractionEnabled = false
        emptyStack.translatesAutoresizingMaskIntoConstraints = false
        emptyStateButton.addSubview(emptyStack)
        NSLayoutConstraint.activate([
            emptyStateButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 78),
            emptyStack.topAnchor.constraint(equalTo: emptyStateButton.topAnchor, constant: 12),
            emptyStack.bottomAnchor.constraint(equalTo: emptyStateButton.bottomAnchor, constant: -12),
            emptyStack.leadingAnchor.constraint(equalTo: emptyStateButton.leadingAnchor, constant: 14),
            emptyStack.trailingAnchor.constraint(equalTo: emptyStateButton.trailingAnchor, constant: -14)
        ])

        rootStack.axis = .vertical
        rootStack.spacing = 6
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        rootStack.addArrangedSubview(hintRow)
        rootStack.addArrangedSubview(emptyStateButton)
        rootStack.addArrangedSubview(gridStack)
        rootStack.addArrangedSubview(scrollView)
        addSubview(rootStack)
        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: topAnchor),
            rootStack.bottomAnchor.constraint(equalTo: bottomAnchor),
            rootStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    func configure(items: [Item], enabled: Bool) {
        let isEmpty = items.isEmpty
        let isRail = items.count >= 3
        emptyStateButton.isHidden = !isEmpty
        emptyStateButton.alpha = enabled ? 1.0 : 0.48
        hintRow.isHidden = !isRail
        gridStack.isHidden = isEmpty || isRail
        scrollView.isHidden = !isRail
        hintLeftLabel.text = "我的车库（\(items.count)/\(GarageStore.maxSlots)）"

        gridStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        railStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        if isEmpty { return }

        var selectedButton: GarageBikeTileButton?
        for item in items {
            let button = GarageBikeTileButton(
                imageName: item.imageName,
                fallbackSymbol: item.fallbackSymbol,
                title: item.title,
                subtitle: item.subtitle
            )
            button.update(
                imageName: item.imageName,
                fallbackSymbol: item.fallbackSymbol,
                title: item.title,
                subtitle: item.subtitle,
                selected: item.selected,
                enabled: enabled
            )
            let slotID = item.id
            button.addAction(UIAction { [weak self] _ in
                self?.onSelectSlot?(slotID)
            }, for: .touchUpInside)

            if isRail {
                button.widthAnchor.constraint(equalToConstant: 138).isActive = true
                railStack.addArrangedSubview(button)
            } else {
                gridStack.addArrangedSubview(button)
            }
            if item.selected { selectedButton = button }
        }

        if isRail, let selectedButton {
            DispatchQueue.main.async {
                self.scrollView.layoutIfNeeded()
                let rect = selectedButton.convert(selectedButton.bounds, to: self.scrollView).insetBy(dx: -12, dy: 0)
                self.scrollView.scrollRectToVisible(rect, animated: true)
            }
        }
    }
}

final class GarageConnectionInfoCard: UIView {
    private let headerControl = UIControl()
    private let badgeLabel = UILabel()
    private let toggleLabel = UILabel()
    private let chevronView = UIImageView(image: UIImage(systemName: "chevron.down", withConfiguration: UIImage.SymbolConfiguration(pointSize: 12, weight: .semibold)))
    private let detailsStack = UIStackView()
    private let wifiValueLabel = UILabel()
    private let canvasValueLabel = UILabel()
    private let protocolValueLabel = UILabel()
    private let liveStatusLabel = UILabel()
    private let tipLabel = UILabel()
    let settingsButton = UIButton(type: .system)
    private(set) var isExpanded = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = ObsidianTheme.cardBackground
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = ObsidianTheme.cardBorder.cgColor
        clipsToBounds = true

        let titleLabel = UILabel()
        titleLabel.text = "仪表连接信息"
        titleLabel.font = .systemFont(ofSize: 13.5, weight: .semibold)
        titleLabel.textColor = ObsidianTheme.textPrimary
        titleLabel.isUserInteractionEnabled = false

        badgeLabel.text = "已同步预设"
        badgeLabel.font = .systemFont(ofSize: 11.5, weight: .medium)
        badgeLabel.textColor = ObsidianTheme.accentBlueSoft
        badgeLabel.setContentHuggingPriority(.required, for: .horizontal)
        badgeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        let badgePill = UIView()
        badgePill.backgroundColor = ObsidianTheme.accentBlue.withAlphaComponent(0.16)
        badgePill.layer.cornerRadius = 9
        badgePill.layer.cornerCurve = .continuous
        badgePill.isUserInteractionEnabled = false
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        badgePill.addSubview(badgeLabel)
        NSLayoutConstraint.activate([
            badgeLabel.topAnchor.constraint(equalTo: badgePill.topAnchor, constant: 2.5),
            badgeLabel.bottomAnchor.constraint(equalTo: badgePill.bottomAnchor, constant: -2.5),
            badgeLabel.leadingAnchor.constraint(equalTo: badgePill.leadingAnchor, constant: 8),
            badgeLabel.trailingAnchor.constraint(equalTo: badgePill.trailingAnchor, constant: -8)
        ])
        badgePill.setContentHuggingPriority(.required, for: .horizontal)
        badgePill.setContentCompressionResistancePriority(.required, for: .horizontal)

        let leftGroup = UIStackView(arrangedSubviews: [titleLabel, badgePill])
        leftGroup.axis = .horizontal
        leftGroup.alignment = .center
        leftGroup.spacing = 8
        leftGroup.isUserInteractionEnabled = false

        toggleLabel.text = "展开"
        toggleLabel.font = .systemFont(ofSize: 12, weight: .regular)
        toggleLabel.textColor = ObsidianTheme.textSecondary
        toggleLabel.isUserInteractionEnabled = false

        chevronView.tintColor = ObsidianTheme.textSecondary
        chevronView.contentMode = .scaleAspectFit
        chevronView.isUserInteractionEnabled = false

        let rightGroup = UIStackView(arrangedSubviews: [toggleLabel, chevronView])
        rightGroup.axis = .horizontal
        rightGroup.alignment = .center
        rightGroup.spacing = 4
        rightGroup.isUserInteractionEnabled = false
        rightGroup.setContentHuggingPriority(.required, for: .horizontal)

        let headerSpacer = UIView()
        headerSpacer.isUserInteractionEnabled = false
        headerSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        headerSpacer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        let headerRow = UIStackView(arrangedSubviews: [leftGroup, headerSpacer, rightGroup])
        headerRow.axis = .horizontal
        headerRow.alignment = .center
        headerRow.spacing = 8
        headerRow.isUserInteractionEnabled = false
        headerRow.translatesAutoresizingMaskIntoConstraints = false
        headerControl.addSubview(headerRow)
        NSLayoutConstraint.activate([
            headerRow.topAnchor.constraint(equalTo: headerControl.topAnchor, constant: 12),
            headerRow.bottomAnchor.constraint(equalTo: headerControl.bottomAnchor, constant: -12),
            headerRow.leadingAnchor.constraint(equalTo: headerControl.leadingAnchor, constant: 15),
            headerRow.trailingAnchor.constraint(equalTo: headerControl.trailingAnchor, constant: -15)
        ])
        headerControl.addTarget(self, action: #selector(toggleExpanded), for: .touchUpInside)

        let divider = UIView()
        divider.backgroundColor = ObsidianTheme.hairline
        divider.heightAnchor.constraint(equalToConstant: 1.0 / UIScreen.main.scale).isActive = true

        let wifiRow = makeInfoRow(title: "Wi-Fi 预设", valueLabel: wifiValueLabel, valueColor: ObsidianTheme.accentBlueSoft, monospaced: true, divider: true)
        let canvasRow = makeInfoRow(title: "画布输出", valueLabel: canvasValueLabel, valueColor: ObsidianTheme.textPrimary, monospaced: true, divider: true)
        let protocolRow = makeInfoRow(title: "仪表协议", valueLabel: protocolValueLabel, valueColor: ObsidianTheme.textPrimary.withAlphaComponent(0.88), monospaced: false, divider: false)

        let rowsStack = UIStackView(arrangedSubviews: [wifiRow, canvasRow, protocolRow])
        rowsStack.axis = .vertical
        rowsStack.spacing = 2

        liveStatusLabel.font = .systemFont(ofSize: 12.5, weight: .medium)
        liveStatusLabel.textColor = ObsidianTheme.accentBlueSoft
        liveStatusLabel.numberOfLines = 0
        liveStatusLabel.isHidden = true

        tipLabel.font = .systemFont(ofSize: 12.5, weight: .regular)
        tipLabel.textColor = ObsidianTheme.textSecondary
        tipLabel.numberOfLines = 0

        var btnConfig = UIButton.Configuration.tinted()
        btnConfig.title = "连接设置"
        btnConfig.cornerStyle = .large
        btnConfig.baseBackgroundColor = ObsidianTheme.accentBlue
        btnConfig.baseForegroundColor = ObsidianTheme.accentBlueSoft
        btnConfig.contentInsets = NSDirectionalEdgeInsets(top: 10, leading: 14, bottom: 10, trailing: 14)
        settingsButton.configuration = btnConfig

        detailsStack.axis = .vertical
        detailsStack.spacing = 10
        detailsStack.isLayoutMarginsRelativeArrangement = true
        detailsStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 0, leading: 15, bottom: 14, trailing: 15)
        [divider, rowsStack, liveStatusLabel, tipLabel, settingsButton].forEach { detailsStack.addArrangedSubview($0) }
        detailsStack.isHidden = true

        let rootStack = UIStackView(arrangedSubviews: [headerControl, detailsStack])
        rootStack.axis = .vertical
        rootStack.spacing = 0
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rootStack)
        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: topAnchor),
            rootStack.bottomAnchor.constraint(equalTo: bottomAnchor),
            rootStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    @objc private func toggleExpanded() {
        isExpanded.toggle()
        toggleLabel.text = isExpanded ? "收起" : "展开"
        UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseInOut]) {
            self.detailsStack.isHidden = !self.isExpanded
            self.chevronView.transform = self.isExpanded ? CGAffineTransform(rotationAngle: .pi) : .identity
            self.superview?.layoutIfNeeded()
        }
    }

    private func makeInfoRow(title: String, valueLabel: UILabel, valueColor: UIColor, monospaced: Bool, divider: Bool) -> UIView {
        let container = UIView()
        let keyLabel = UILabel()
        keyLabel.text = title
        keyLabel.font = .systemFont(ofSize: 12.5, weight: .regular)
        keyLabel.textColor = ObsidianTheme.textSecondary
        keyLabel.setContentHuggingPriority(.required, for: .horizontal)
        keyLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        valueLabel.font = monospaced ? .monospacedSystemFont(ofSize: 12.5, weight: .medium) : .systemFont(ofSize: 12.5, weight: .regular)
        valueLabel.textColor = valueColor
        valueLabel.textAlignment = .right
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.78

        let row = UIStackView(arrangedSubviews: [keyLabel, valueLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 10
        row.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: container.topAnchor, constant: 6),
            row.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -6),
            row.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])

        if divider {
            let line = UIView()
            line.backgroundColor = ObsidianTheme.hairline
            line.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview(line)
            NSLayoutConstraint.activate([
                line.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                line.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                line.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                line.heightAnchor.constraint(equalToConstant: 1.0 / UIScreen.main.scale)
            ])
        }
        return container
    }

    func apply(_ model: GarageShowroomModel) {
        wifiValueLabel.text = model.fullWiFi
        canvasValueLabel.text = model.canvasSpec
        protocolValueLabel.text = model.protocolSpec
        tipLabel.text = model.tip
    }

    func updateStatus(_ message: String) {
        let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
        liveStatusLabel.text = trimmed
        liveStatusLabel.isHidden = trimmed.isEmpty
    }
}

final class GarageTimeSyncCard: UIView {
    enum SyncState: Equatable {
        case idle
        case syncing
        case synced(Date)
        case failed(String)
    }

    var onTapSync: (() -> Void)?

    private let statusPill = UIView()
    private let statusLabel = UILabel()
    private let modeLabel = UILabel()
    private let clockLabel = UILabel()
    private let dateLabel = UILabel()
    private let syncButton = UIButton(type: .system)
    private let errorContainer = UIView()
    private let errorLabel = UILabel()

    private var clockTimer: Timer?
    private var currentState: SyncState = .idle
    private var isSyncButtonEnabled = true

    private static let clockFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()

    private static let shortTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = "yyyy-MM-dd EEE"
        return formatter
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    deinit {
        clockTimer?.invalidate()
    }

    private func setup() {
        backgroundColor = ObsidianTheme.cardBackground
        layer.cornerRadius = 18
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = ObsidianTheme.cardBorder.cgColor
        clipsToBounds = true

        let iconBadge = UIView()
        iconBadge.backgroundColor = ObsidianTheme.accentBlue.withAlphaComponent(0.18)
        iconBadge.layer.cornerRadius = 7
        iconBadge.layer.cornerCurve = .continuous
        iconBadge.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            iconBadge.widthAnchor.constraint(equalToConstant: 22),
            iconBadge.heightAnchor.constraint(equalToConstant: 22)
        ])

        let iconView = UIImageView(image: UIImage(
            systemName: "clock.arrow.2.circlepath",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 11.5, weight: .semibold)
        ))
        iconView.tintColor = ObsidianTheme.accentBlueSoft
        iconView.contentMode = .scaleAspectFit
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconBadge.addSubview(iconView)
        NSLayoutConstraint.activate([
            iconView.centerXAnchor.constraint(equalTo: iconBadge.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBadge.centerYAnchor)
        ])

        let titleLabel = UILabel()
        titleLabel.text = "仪表校时"
        titleLabel.font = .systemFont(ofSize: 13.5, weight: .semibold)
        titleLabel.textColor = ObsidianTheme.textPrimary
        titleLabel.setContentHuggingPriority(.required, for: .horizontal)
        titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        statusPill.layer.cornerRadius = 9
        statusPill.layer.cornerCurve = .continuous
        statusPill.setContentHuggingPriority(.required, for: .horizontal)
        statusPill.setContentCompressionResistancePriority(.required, for: .horizontal)

        statusLabel.font = .systemFont(ofSize: 11.5, weight: .medium)
        statusLabel.setContentHuggingPriority(.required, for: .horizontal)
        statusLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusPill.addSubview(statusLabel)
        NSLayoutConstraint.activate([
            statusLabel.topAnchor.constraint(equalTo: statusPill.topAnchor, constant: 2.5),
            statusLabel.bottomAnchor.constraint(equalTo: statusPill.bottomAnchor, constant: -2.5),
            statusLabel.leadingAnchor.constraint(equalTo: statusPill.leadingAnchor, constant: 8),
            statusLabel.trailingAnchor.constraint(equalTo: statusPill.trailingAnchor, constant: -8)
        ])

        let leftTopGroup = UIStackView(arrangedSubviews: [iconBadge, titleLabel, statusPill])
        leftTopGroup.axis = .horizontal
        leftTopGroup.alignment = .center
        leftTopGroup.spacing = 8

        let topSpacer = UIView()
        topSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        topSpacer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        modeLabel.text = "待机快校"
        modeLabel.font = .systemFont(ofSize: 11.5, weight: .regular)
        modeLabel.textColor = ObsidianTheme.textSecondary
        modeLabel.setContentHuggingPriority(.required, for: .horizontal)
        modeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let topRow = UIStackView(arrangedSubviews: [leftTopGroup, topSpacer, modeLabel])
        topRow.axis = .horizontal
        topRow.alignment = .center
        topRow.spacing = 8

        clockLabel.font = .monospacedDigitSystemFont(ofSize: 22, weight: .bold)
        clockLabel.textColor = ObsidianTheme.textPrimary
        clockLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        dateLabel.font = .systemFont(ofSize: 11.5, weight: .regular)
        dateLabel.textColor = ObsidianTheme.textSecondary
        dateLabel.adjustsFontSizeToFitWidth = true
        dateLabel.minimumScaleFactor = 0.85

        let clockStack = UIStackView(arrangedSubviews: [clockLabel, dateLabel])
        clockStack.axis = .vertical
        clockStack.spacing = 2
        clockStack.alignment = .leading

        let mainSpacer = UIView()
        mainSpacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        mainSpacer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        syncButton.setContentHuggingPriority(.required, for: .horizontal)
        syncButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        syncButton.addAction(UIAction { [weak self] _ in self?.onTapSync?() }, for: .touchUpInside)

        let mainRow = UIStackView(arrangedSubviews: [clockStack, mainSpacer, syncButton])
        mainRow.axis = .horizontal
        mainRow.alignment = .center
        mainRow.spacing = 10

        errorContainer.backgroundColor = ObsidianTheme.warningAmber.withAlphaComponent(0.12)
        errorContainer.layer.cornerRadius = 10
        errorContainer.layer.cornerCurve = .continuous
        errorContainer.isHidden = true

        errorLabel.font = .systemFont(ofSize: 11.5, weight: .regular)
        errorLabel.textColor = ObsidianTheme.warningYellow
        errorLabel.numberOfLines = 0
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorContainer.addSubview(errorLabel)
        NSLayoutConstraint.activate([
            errorLabel.topAnchor.constraint(equalTo: errorContainer.topAnchor, constant: 7),
            errorLabel.bottomAnchor.constraint(equalTo: errorContainer.bottomAnchor, constant: -7),
            errorLabel.leadingAnchor.constraint(equalTo: errorContainer.leadingAnchor, constant: 10),
            errorLabel.trailingAnchor.constraint(equalTo: errorContainer.trailingAnchor, constant: -10)
        ])

        let rootStack = UIStackView(arrangedSubviews: [topRow, mainRow, errorContainer])
        rootStack.axis = .vertical
        rootStack.spacing = 10
        rootStack.isLayoutMarginsRelativeArrangement = true
        rootStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 13, leading: 15, bottom: 13, trailing: 15)
        rootStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(rootStack)
        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: topAnchor),
            rootStack.bottomAnchor.constraint(equalTo: bottomAnchor),
            rootStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rootStack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        refreshClockText()
        applyStateAppearance()
    }

    func configure(modeText: String, state: SyncState, enabled: Bool) {
        modeLabel.text = modeText
        currentState = state
        isSyncButtonEnabled = enabled
        applyStateAppearance()
    }

    func setClockActive(_ active: Bool) {
        if active {
            refreshClockText()
            guard clockTimer == nil else { return }
            let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.refreshClockText()
            }
            RunLoop.main.add(timer, forMode: .common)
            clockTimer = timer
        } else {
            clockTimer?.invalidate()
            clockTimer = nil
        }
    }

    private func refreshClockText() {
        let now = Date()
        clockLabel.text = Self.clockFormatter.string(from: now)
        let offsetSeconds = TimeZone.current.secondsFromGMT(for: now)
        let sign = offsetSeconds >= 0 ? "+" : "-"
        let absSeconds = abs(offsetSeconds)
        let hours = absSeconds / 3600
        let minutes = (absSeconds % 3600) / 60
        let zoneText = minutes == 0 ? "UTC\(sign)\(hours)" : String(format: "UTC%@%d:%02d", sign, hours, minutes)
        dateLabel.text = "\(Self.dateFormatter.string(from: now)) · \(zoneText)"
    }

    private func applyStateAppearance() {
        var config = UIButton.Configuration.filled()
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 9, leading: 14, bottom: 9, trailing: 14)
        config.imagePadding = 5
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = .systemFont(ofSize: 12.5, weight: .semibold)
            return outgoing
        }

        switch currentState {
        case .idle:
            statusPill.backgroundColor = UIColor.white.withAlphaComponent(0.08)
            statusLabel.text = "待校准"
            statusLabel.textColor = ObsidianTheme.textSecondary
            config.title = "立即校时"
            config.image = UIImage(systemName: "clock.arrow.2.circlepath",
                                   withConfiguration: UIImage.SymbolConfiguration(pointSize: 11.5, weight: .semibold))
            config.baseBackgroundColor = ObsidianTheme.accentBlue
            config.baseForegroundColor = .white
            config.showsActivityIndicator = false
            syncButton.layer.borderWidth = 0
            syncButton.isEnabled = isSyncButtonEnabled
            errorContainer.isHidden = true
            errorLabel.text = nil

        case .syncing:
            statusPill.backgroundColor = ObsidianTheme.accentBlue.withAlphaComponent(0.18)
            statusLabel.text = "校时中…"
            statusLabel.textColor = ObsidianTheme.accentBlueSoft
            config.title = "校时中…"
            config.image = nil
            config.baseBackgroundColor = ObsidianTheme.accentBlue
            config.baseForegroundColor = .white
            config.showsActivityIndicator = true
            syncButton.layer.borderWidth = 0
            syncButton.isEnabled = false
            errorContainer.isHidden = true
            errorLabel.text = nil

        case .synced(let date):
            let timeText = Self.shortTimeFormatter.string(from: date)
            statusPill.backgroundColor = ObsidianTheme.runningGreen.withAlphaComponent(0.18)
            statusLabel.text = "已同步 \(timeText)"
            statusLabel.textColor = ObsidianTheme.runningGreen
            config.title = "再次校时"
            config.image = UIImage(systemName: "checkmark",
                                   withConfiguration: UIImage.SymbolConfiguration(pointSize: 11.5, weight: .bold))
            config.baseBackgroundColor = ObsidianTheme.runningGreen.withAlphaComponent(0.18)
            config.baseForegroundColor = ObsidianTheme.runningGreen
            config.showsActivityIndicator = false
            syncButton.layer.borderWidth = 1
            syncButton.layer.borderColor = ObsidianTheme.runningGreen.withAlphaComponent(0.35).cgColor
            syncButton.isEnabled = isSyncButtonEnabled
            errorContainer.isHidden = true
            errorLabel.text = nil

        case .failed(let message):
            statusPill.backgroundColor = ObsidianTheme.stopRed.withAlphaComponent(0.18)
            statusLabel.text = "校时失败"
            statusLabel.textColor = ObsidianTheme.stopRed
            config.title = "立即校时"
            config.image = UIImage(systemName: "clock.arrow.2.circlepath",
                                   withConfiguration: UIImage.SymbolConfiguration(pointSize: 11.5, weight: .semibold))
            config.baseBackgroundColor = ObsidianTheme.accentBlue
            config.baseForegroundColor = .white
            config.showsActivityIndicator = false
            syncButton.layer.borderWidth = 0
            syncButton.isEnabled = isSyncButtonEnabled
            let trimmed = message.trimmingCharacters(in: .whitespacesAndNewlines)
            errorLabel.text = trimmed
            errorContainer.isHidden = trimmed.isEmpty
        }

        syncButton.configuration = config
    }
}
