import UIKit

enum ObsidianTheme {
    static let pageBackground = UIColor(red: 11.0 / 255.0, green: 13.0 / 255.0, blue: 18.0 / 255.0, alpha: 1.0)
    static let cardBackground = UIColor(red: 21.0 / 255.0, green: 25.0 / 255.0, blue: 34.0 / 255.0, alpha: 1.0)
    static let stageTop = UIColor(red: 23.0 / 255.0, green: 29.0 / 255.0, blue: 41.0 / 255.0, alpha: 1.0)
    static let stageBottom = UIColor(red: 15.0 / 255.0, green: 19.0 / 255.0, blue: 27.0 / 255.0, alpha: 1.0)
    static let accentBlue = UIColor(red: 10.0 / 255.0, green: 132.0 / 255.0, blue: 255.0 / 255.0, alpha: 1.0)
    static let accentBlueSoft = UIColor(red: 102.0 / 255.0, green: 178.0 / 255.0, blue: 255.0 / 255.0, alpha: 1.0)
    static let runningGreen = UIColor(red: 52.0 / 255.0, green: 199.0 / 255.0, blue: 89.0 / 255.0, alpha: 1.0)
    static let stopRed = UIColor(red: 255.0 / 255.0, green: 59.0 / 255.0, blue: 48.0 / 255.0, alpha: 1.0)
    static let cardBorder = UIColor.white.withAlphaComponent(0.08)
    static let hairline = UIColor.white.withAlphaComponent(0.06)
    static let textPrimary = UIColor.white
    static let textSecondary = UIColor(red: 235.0 / 255.0, green: 235.0 / 255.0, blue: 245.0 / 255.0, alpha: 0.68)
    static let textMuted = UIColor(red: 235.0 / 255.0, green: 235.0 / 255.0, blue: 245.0 / 255.0, alpha: 0.56)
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
}

final class GarageShowroomStageView: UIView {
    private let backgroundGradient = CAGradientLayer()
    private let ambientGlow = CAGradientLayer()
    private let floorGlow = CAGradientLayer()
    private let stageContainer = UIView()
    private let tagLabel = UILabel()
    private let nameLabel = UILabel()
    private let versionLabel = UILabel()
    private let bikeImageView = UIImageView()
    private let specLabel = UILabel()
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
        nameLabel.minimumScaleFactor = 0.78

        let titleColumn = UIStackView(arrangedSubviews: [tagLabel, nameLabel])
        titleColumn.axis = .vertical
        titleColumn.spacing = 2

        versionLabel.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        versionLabel.textColor = ObsidianTheme.textSecondary
        versionLabel.textAlignment = .center
        let versionPill = UIView()
        versionPill.backgroundColor = UIColor.white.withAlphaComponent(0.08)
        versionPill.layer.cornerRadius = 11
        versionPill.layer.cornerCurve = .continuous
        versionLabel.translatesAutoresizingMaskIntoConstraints = false
        versionPill.addSubview(versionLabel)
        NSLayoutConstraint.activate([
            versionLabel.topAnchor.constraint(equalTo: versionPill.topAnchor, constant: 4),
            versionLabel.bottomAnchor.constraint(equalTo: versionPill.bottomAnchor, constant: -4),
            versionLabel.leadingAnchor.constraint(equalTo: versionPill.leadingAnchor, constant: 10),
            versionLabel.trailingAnchor.constraint(equalTo: versionPill.trailingAnchor, constant: -10)
        ])
        versionPill.setContentHuggingPriority(.required, for: .horizontal)
        versionPill.setContentCompressionResistancePriority(.required, for: .horizontal)

        let headerRow = UIStackView(arrangedSubviews: [titleColumn, versionPill])
        headerRow.axis = .horizontal
        headerRow.alignment = .top
        headerRow.spacing = 10

        floorGlow.type = .radial
        floorGlow.colors = [
            ObsidianTheme.accentBlue.withAlphaComponent(0.36).cgColor,
            ObsidianTheme.accentBlue.withAlphaComponent(0.0).cgColor
        ]
        floorGlow.startPoint = CGPoint(x: 0.5, y: 0.5)
        floorGlow.endPoint = CGPoint(x: 1.0, y: 1.0)
        stageContainer.layer.addSublayer(floorGlow)

        bikeImageView.contentMode = .scaleAspectFit
        bikeImageView.tintColor = ObsidianTheme.accentBlueSoft
        bikeImageView.translatesAutoresizingMaskIntoConstraints = false
        bikeImageView.layer.shadowColor = UIColor.black.cgColor
        bikeImageView.layer.shadowOpacity = 0.52
        bikeImageView.layer.shadowRadius = 14
        bikeImageView.layer.shadowOffset = CGSize(width: 0, height: 10)
        stageContainer.addSubview(bikeImageView)
        NSLayoutConstraint.activate([
            stageContainer.heightAnchor.constraint(equalToConstant: 170),
            bikeImageView.topAnchor.constraint(equalTo: stageContainer.topAnchor, constant: 4),
            bikeImageView.bottomAnchor.constraint(equalTo: stageContainer.bottomAnchor, constant: -4),
            bikeImageView.leadingAnchor.constraint(equalTo: stageContainer.leadingAnchor, constant: 6),
            bikeImageView.trailingAnchor.constraint(equalTo: stageContainer.trailingAnchor, constant: -6)
        ])

        specLabel.font = .systemFont(ofSize: 12, weight: .regular)
        specLabel.textColor = ObsidianTheme.textSecondary
        specLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        wifiLabel.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        wifiLabel.textColor = ObsidianTheme.textPrimary
        wifiLabel.textAlignment = .right
        wifiLabel.setContentHuggingPriority(.required, for: .horizontal)

        let footerRow = UIStackView(arrangedSubviews: [specLabel, wifiLabel])
        footerRow.axis = .horizontal
        footerRow.alignment = .center
        footerRow.spacing = 8

        let contentStack = UIStackView(arrangedSubviews: [headerRow, stageContainer, footerRow])
        contentStack.axis = .vertical
        contentStack.spacing = 6
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            contentStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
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

    func apply(_ model: GarageShowroomModel, animated: Bool = true) {
        tagLabel.text = model.tag
        nameLabel.text = model.name
        versionLabel.text = model.versionText
        specLabel.text = model.stageSpec
        wifiLabel.text = model.shortWiFi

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

        if animated, window != nil {
            UIView.transition(with: bikeImageView, duration: 0.22, options: .transitionCrossDissolve) {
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

    override var isSelected: Bool {
        didSet { updateAppearance() }
    }

    override var isEnabled: Bool {
        didSet { updateAppearance() }
    }

    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.14) {
                self.transform = self.isHighlighted ? CGAffineTransform(scaleX: 0.97, y: 0.97) : .identity
            }
        }
    }

    init(imageName: String, title: String, subtitle: String) {
        super.init(frame: .zero)
        setup(imageName: imageName, title: title, subtitle: subtitle)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup(imageName: "", title: "", subtitle: "")
    }

    private func setup(imageName: String, title: String, subtitle: String) {
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        isAccessibilityElement = true
        accessibilityTraits = .button

        imageView.image = UIImage(named: imageName)
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false
        imageView.layer.shadowColor = UIColor.black.cgColor
        imageView.layer.shadowOpacity = 0.45
        imageView.layer.shadowRadius = 6
        imageView.layer.shadowOffset = CGSize(width: 0, height: 4)
        imageView.heightAnchor.constraint(equalToConstant: 44).isActive = true

        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.76
        titleLabel.isUserInteractionEnabled = false

        subtitleLabel.text = subtitle
        subtitleLabel.font = .monospacedSystemFont(ofSize: 11.5, weight: .regular)
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 1
        subtitleLabel.adjustsFontSizeToFitWidth = true
        subtitleLabel.minimumScaleFactor = 0.8
        subtitleLabel.isUserInteractionEnabled = false

        let stack = UIStackView(arrangedSubviews: [imageView, titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.alignment = .fill
        stack.spacing = 4
        stack.isUserInteractionEnabled = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8)
        ])

        accessibilityLabel = "\(title)，\(subtitle)"
        updateAppearance()
    }

    func update(title: String, subtitle: String, selected: Bool, enabled: Bool) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        accessibilityLabel = "\(title)，\(subtitle)"
        isSelected = selected
        isEnabled = enabled
    }

    private func updateAppearance() {
        backgroundColor = isSelected ? ObsidianTheme.accentBlue.withAlphaComponent(0.18) : UIColor.white.withAlphaComponent(0.05)
        layer.borderColor = isSelected ? ObsidianTheme.accentBlue.cgColor : ObsidianTheme.cardBorder.cgColor
        layer.borderWidth = isSelected ? 1.5 : 1.0
        titleLabel.textColor = isSelected ? ObsidianTheme.accentBlueSoft : ObsidianTheme.textPrimary
        subtitleLabel.textColor = isSelected ? ObsidianTheme.accentBlueSoft.withAlphaComponent(0.85) : ObsidianTheme.textMuted
        alpha = isEnabled ? 1.0 : 0.45
    }
}

final class GarageConnectionInfoCard: UIView {
    private let badgeLabel = UILabel()
    private let wifiValueLabel = UILabel()
    private let canvasValueLabel = UILabel()
    private let protocolValueLabel = UILabel()
    private let liveStatusLabel = UILabel()
    private let tipLabel = UILabel()
    let settingsButton = UIButton(type: .system)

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
        layer.cornerRadius = 20
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = ObsidianTheme.cardBorder.cgColor

        let titleLabel = UILabel()
        titleLabel.text = "仪表连接信息"
        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = ObsidianTheme.textPrimary

        badgeLabel.text = "已同步预设"
        badgeLabel.font = .systemFont(ofSize: 12, weight: .medium)
        badgeLabel.textColor = ObsidianTheme.accentBlueSoft
        let badgePill = UIView()
        badgePill.backgroundColor = ObsidianTheme.accentBlue.withAlphaComponent(0.16)
        badgePill.layer.cornerRadius = 10
        badgePill.layer.cornerCurve = .continuous
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false
        badgePill.addSubview(badgeLabel)
        NSLayoutConstraint.activate([
            badgeLabel.topAnchor.constraint(equalTo: badgePill.topAnchor, constant: 3),
            badgeLabel.bottomAnchor.constraint(equalTo: badgePill.bottomAnchor, constant: -3),
            badgeLabel.leadingAnchor.constraint(equalTo: badgePill.leadingAnchor, constant: 9),
            badgeLabel.trailingAnchor.constraint(equalTo: badgePill.trailingAnchor, constant: -9)
        ])
        badgePill.setContentHuggingPriority(.required, for: .horizontal)

        let headerRow = UIStackView(arrangedSubviews: [titleLabel, badgePill])
        headerRow.axis = .horizontal
        headerRow.alignment = .center
        headerRow.spacing = 8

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

        let stack = UIStackView(arrangedSubviews: [headerRow, rowsStack, liveStatusLabel, tipLabel, settingsButton])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 15),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -15),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16)
        ])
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
