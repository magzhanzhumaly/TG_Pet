import UIKit

enum BubblePosition {
    case single   // одно сообщение от отправителя
    case first    // первое в группе его сообщений
    case middle   // между другими его сообщениями
    case last     // последнее в группе (с хвостиком)
}

final class MessageCell: UITableViewCell {
    
    private let bubbleView = UIView()
    private let messageLabel = UILabel()
    private let timeLabel = UILabel()
    
    private let messageImageView = UIImageView()
    private var imageHeightConstraint: NSLayoutConstraint!
    
    private var myImageView: UIImageView?
    
    // private let replyContainer = UIView()
    // private let replyBarView = UIView()
    // private let replyTitleLabel = UILabel()
    // private let replySubtitleLabel = UILabel()
    // private let replyImageView = UIImageView()

    // private var replyHeightConstraint: NSLayoutConstraint!

    private var leadingConstraint: NSLayoutConstraint!
    private var trailingConstraint: NSLayoutConstraint!

    private static let timeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm"
        return df
    }()
    
    private let outgoingBubbleColor = UIColor(
        red: 225/255,
        green: 254/255,
        blue: 198/255,
        alpha: 1
    )

    private let incomingBubbleColor = UIColor.white

    private var bubbleShapeLayer: CAShapeLayer?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        setupViews()
        setupLayout()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private var currentIsOutgoing: Bool = false
    private var currentPosition: BubblePosition = .single
    
    
    override func layoutSubviews() {
        super.layoutSubviews()
        // К этому моменту bubbleView уже имеет корректный frame/bounds
        applyBubbleShape(isOutgoing: currentIsOutgoing, position: currentPosition)
        updateTail(isOutgoing: currentIsOutgoing, position: currentPosition)
    }
    
    
    override func prepareForReuse() {
        super.prepareForReuse()

        messageLabel.text = nil
        timeLabel.text = nil

        // replyTitleLabel.text = nil
        // replySubtitleLabel.text = nil
        // replyImageView.image = nil
        //
        // replyContainer.isHidden = true
        //
        // replyHeightConstraint.constant = 0

        bubbleShapeLayer?.removeFromSuperlayer()
        bubbleShapeLayer = nil

        tailLayer?.removeFromSuperlayer()
        tailLayer = nil

        currentIsOutgoing = false
        currentPosition = .single

        messageImageView.image = nil
        messageImageView.isHidden = true
        imageHeightConstraint?.constant = 0

        setNeedsLayout()
    }
        
    private func setupViews() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        bubbleView.layer.cornerRadius = 16
        bubbleView.clipsToBounds = false
        contentView.addSubview(bubbleView)

        // replyContainer.backgroundColor = UIColor.systemGray6.withAlphaComponent(0.9)
        // replyContainer.layer.cornerRadius = 10
        // replyContainer.clipsToBounds = true
        // bubbleView.addSubview(replyContainer)

        // replyBarView.backgroundColor = .systemBlue
        // replyContainer.addSubview(replyBarView)

        // replyTitleLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        // replyTitleLabel.textColor = .systemBlue
        // replyContainer.addSubview(replyTitleLabel)

        // replySubtitleLabel.font = .systemFont(ofSize: 13)
        // replySubtitleLabel.textColor = .secondaryLabel
        // replySubtitleLabel.numberOfLines = 2
        // replyContainer.addSubview(replySubtitleLabel)

        // replyImageView.contentMode = .scaleAspectFill
        // replyImageView.clipsToBounds = true
        // replyImageView.layer.cornerRadius = 8
        // replyContainer.addSubview(replyImageView)

        messageLabel.numberOfLines = 0
        messageLabel.font = UIFont.systemFont(ofSize: 16)
        bubbleView.addSubview(messageLabel)
        
        messageImageView.contentMode = .scaleAspectFill
        messageImageView.clipsToBounds = true
        messageImageView.layer.cornerRadius = 8
        bubbleView.addSubview(messageImageView)
        
        messageImageView.translatesAutoresizingMaskIntoConstraints = false
        
        timeLabel.font = UIFont.systemFont(ofSize: 12)
        timeLabel.textColor = .secondaryLabel
        bubbleView.addSubview(timeLabel)
    }
    
    private func setupLayout() {
        bubbleView.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        // replyContainer.translatesAutoresizingMaskIntoConstraints = false
        // replyBarView.translatesAutoresizingMaskIntoConstraints = false
        // replyTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        // replySubtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        // replyImageView.translatesAutoresizingMaskIntoConstraints = false

        leadingConstraint = bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10)
        trailingConstraint = bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10)

        NSLayoutConstraint.activate([
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            leadingConstraint
        ])
        trailingConstraint.isActive = false
        let maxWidthConstraint = bubbleView.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.75)
        maxWidthConstraint.isActive = true

        // replyHeightConstraint = replyContainer.heightAnchor.constraint(equalToConstant: 0)
        // replyHeightConstraint.isActive = true
        //
        // NSLayoutConstraint.activate([
        //     replyContainer.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 4),
        //     replyContainer.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 8),
        //     replyContainer.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -8),
        //     replyHeightConstraint
        // ])
        //
        // NSLayoutConstraint.activate([
        //     replyBarView.leadingAnchor.constraint(equalTo: replyContainer.leadingAnchor),
        //     replyBarView.topAnchor.constraint(equalTo: replyContainer.topAnchor),
        //     replyBarView.bottomAnchor.constraint(equalTo: replyContainer.bottomAnchor),
        //     replyBarView.widthAnchor.constraint(equalToConstant: 3)
        // ])
        //
        // NSLayoutConstraint.activate([
        //     replyTitleLabel.topAnchor.constraint(equalTo: replyContainer.topAnchor, constant: 4),
        //     replyTitleLabel.leadingAnchor.constraint(equalTo: replyBarView.trailingAnchor, constant: 6),
        //     replyTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: replyImageView.leadingAnchor, constant: -6),
        //
        //     replySubtitleLabel.topAnchor.constraint(equalTo: replyTitleLabel.bottomAnchor, constant: 2),
        //     replySubtitleLabel.leadingAnchor.constraint(equalTo: replyTitleLabel.leadingAnchor),
        //     replySubtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: replyImageView.leadingAnchor, constant: -6),
        //     replySubtitleLabel.bottomAnchor.constraint(equalTo: replyContainer.bottomAnchor, constant: -4),
        //
        //     replyImageView.trailingAnchor.constraint(equalTo: replyContainer.trailingAnchor, constant: -6),
        //     replyImageView.centerYAnchor.constraint(equalTo: replyContainer.centerYAnchor),
        //     replyImageView.widthAnchor.constraint(equalToConstant: 48),
        //     replyImageView.heightAnchor.constraint(equalToConstant: 48)
        // ])

        NSLayoutConstraint.activate([
            // messageImageView.topAnchor.constraint(equalTo: replyContainer.bottomAnchor, constant: 4),
            messageImageView.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 4),
            messageImageView.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 8),

            messageLabel.topAnchor.constraint(equalTo: messageImageView.bottomAnchor, constant: 4),
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 8),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -8),

            timeLabel.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 4),
            timeLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -8),
            timeLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -4)
        ])

        imageHeightConstraint = messageImageView.heightAnchor.constraint(equalToConstant: 0)
        imageHeightConstraint.isActive = true
        
        let imageWidthConstraint = messageImageView.widthAnchor.constraint(equalTo: messageImageView.heightAnchor)
        imageWidthConstraint.isActive = true
    }

    
    func configure(with message: Message,
                   repliedTo: Message?,
                   currentUserId: String,
                   position: BubblePosition) {

        let isOutgoing = message.senderId == currentUserId
        currentIsOutgoing = isOutgoing
        currentPosition = position

        messageLabel.text = message.text
        timeLabel.text = Self.timeFormatter.string(from: message.createdAt)

        if isOutgoing {
            // Outgoing: pin to the right, free on the left
            trailingConstraint.constant = -10
            trailingConstraint.isActive = true
            leadingConstraint.isActive = false
            messageLabel.textColor = .black
        } else {
            // Incoming: pin to the left, free on the right
            leadingConstraint.constant = 10
            leadingConstraint.isActive = true
            trailingConstraint.isActive = false
            messageLabel.textColor = .label
        }

        // configureReplyPreview(with: repliedTo, isOutgoing: isOutgoing)

        if let imageName = message.imageAssetName,
           let image = UIImage(named: imageName) {
            messageImageView.isHidden = false
            messageImageView.image = image

            imageHeightConstraint.constant = 74

            messageLabel.text = message.text
        } else {
            messageImageView.isHidden = true
            messageImageView.image = nil
            imageHeightConstraint.constant = 0

            messageLabel.text = message.text
        }
        
        setNeedsLayout()
    }
    
    // private func configureReplyPreview(with repliedTo: Message?, isOutgoing: Bool) {
    //     replyTitleLabel.text = nil
    //     replySubtitleLabel.text = nil
    //     replyImageView.image = nil
    //
    //     guard let replied = repliedTo else {
    //         replyContainer.isHidden = true
    //         replyHeightConstraint.constant = 0
    //         return
    //     }
    //
    //     replyContainer.isHidden = false
    //     replyHeightConstraint.constant = 56
    //
    //     if let imageName = replied.imageAssetName,
    //        let image = UIImage(named: imageName) {
    //
    //         replyImageView.isHidden = false
    //         replyImageView.image = image
    //
    //         replyTitleLabel.text = imageName
    //
    //         if let text = replied.text, !text.isEmpty {
    //             replySubtitleLabel.text = text
    //         } else {
    //             replySubtitleLabel.text = "Image"
    //         }
    //         replyHeightConstraint.constant = 74
    //     } else {
    //         replyImageView.isHidden = true
    //
    //         replyTitleLabel.text = "Reply"
    //         replySubtitleLabel.text = replied.text
    //         replyHeightConstraint.constant = 44
    //     }
    // }
    

    private func applyBubbleShape(isOutgoing: Bool, position: BubblePosition) {
        let big: CGFloat = 17
        let small: CGFloat = 7

        let bounds = bubbleView.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }

        bubbleShapeLayer?.removeFromSuperlayer()
        bubbleShapeLayer = nil

        struct CornerRadii {
            var tl: CGFloat
            var tr: CGFloat
            var br: CGFloat
            var bl: CGFloat
        }

        var radii = CornerRadii(tl: big, tr: big, br: big, bl: big)

        switch position {
        case .single:
            break

        case .middle:
            radii = CornerRadii(tl: small, tr: small, br: small, bl: small)

        case .first:
            if isOutgoing {
                radii = CornerRadii(
                    tl: big,
                    tr: big,
                    br: small,
                    bl: big
                )
            } else {
                radii = CornerRadii(
                    tl: big,
                    tr: big,
                    br: big,
                    bl: small
                )
            }

        case .last:
            if isOutgoing {
                radii = CornerRadii(
                    tl: big,
                    tr: small,
                    br: big,
                    bl: big
                )
            } else {
                // слева (внешняя сторона — левая)
                radii = CornerRadii(
                    tl: small,
                    tr: big,
                    br: big,
                    bl: big
                )
            }
        }

        let path = UIBezierPath()

        let minX = bounds.minX
        let maxX = bounds.maxX
        let minY = bounds.minY
        let maxY = bounds.maxY

        path.move(to: CGPoint(x: minX + radii.tl, y: minY))

        path.addLine(to: CGPoint(x: maxX - radii.tr, y: minY))
        path.addQuadCurve(
            to: CGPoint(x: maxX, y: minY + radii.tr),
            controlPoint: CGPoint(x: maxX, y: minY)
        )

        path.addLine(to: CGPoint(x: maxX, y: maxY - radii.br))
        
        path.addQuadCurve(
            to: CGPoint(x: maxX - radii.br, y: maxY),
            controlPoint: CGPoint(x: maxX, y: maxY)
        )

        path.addLine(to: CGPoint(x: minX + radii.bl, y: maxY))
        path.addQuadCurve(
            to: CGPoint(x: minX, y: maxY - radii.bl),
            controlPoint: CGPoint(x: minX, y: maxY)
        )

        path.addLine(to: CGPoint(x: minX, y: minY + radii.tl))
        path.addQuadCurve(
            to: CGPoint(x: minX + radii.tl, y: minY),
            controlPoint: CGPoint(x: minX, y: minY)
        )

        path.close()

        let shape = CAShapeLayer()
        shape.path = path.cgPath

        shape.fillColor = (isOutgoing ? outgoingBubbleColor : incomingBubbleColor).cgColor

        bubbleView.layer.insertSublayer(shape, at: 0)
        bubbleShapeLayer = shape
    }
    
    private var tailLayer: CAShapeLayer?

    private func updateTail(isOutgoing: Bool, position: BubblePosition) {
        tailLayer?.removeFromSuperlayer()
        tailLayer = nil

        guard position == .last || position == .single else { return }

        let frame = bubbleView.frame
        guard frame.width > 0, frame.height > 0 else { return }

        let tail = CAShapeLayer()
        let path = UIBezierPath()

        let tailSize: CGFloat = 6
        let insetY: CGFloat = 10
        let offset: CGFloat = 5

        if isOutgoing {
            let start = CGPoint(x: frame.maxX - tailSize + offset,
                                y: frame.maxY - insetY - tailSize)
            let tip   = CGPoint(x: frame.maxX + tailSize / 2 + offset,
                                y: frame.maxY - insetY)
            let end   = CGPoint(x: frame.maxX - tailSize + offset,
                                y: frame.maxY - insetY)

            path.move(to: start)
            path.addLine(to: tip)
            path.addLine(to: end)
        } else {
            let start = CGPoint(x: frame.minX + tailSize - offset,
                                y: frame.maxY - insetY - tailSize)
            let tip   = CGPoint(x: frame.minX - tailSize / 2 - offset,
                                y: frame.maxY - insetY)
            let end   = CGPoint(x: frame.minX + tailSize - offset,
                                y: frame.maxY - insetY)

            path.move(to: start)
            path.addLine(to: tip)
            path.addLine(to: end)
        }

        path.close()

        tail.path = path.cgPath

        let outgoingColor = UIColor(red: 225/255, green: 254/255, blue: 198/255, alpha: 1).cgColor
        let incomingColor = UIColor.white.cgColor
        tail.fillColor = (isOutgoing ? outgoingColor : incomingColor)
        tail.strokeColor = nil

        contentView.layer.addSublayer(tail)
        tailLayer = tail
    }
}
