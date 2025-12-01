import UIKit

final class MessageInputBar: UIView, UITextViewDelegate {
    
    private let stackView = UIStackView()
    private let attachButton = UIButton(type: .system)
    private let textContainerView = UIView()
    private let textView = UITextView()
    private let placeholderLabel = UILabel()
    let micButton = UIButton(type: .custom)
    
    private let minHeight: CGFloat = 33
    private let maxHeight: CGFloat = 100
    private var textViewHeightConstraint: NSLayoutConstraint!
    
    private var recordingStartDate: Date?
    
    var onVoiceRecordingStart: (() -> Void)?
    var onVoiceRecordingFinish: ((TimeInterval) -> Void)?
    var onAttachTapped: (() -> Void)?
    
    var onSendTapped: ((String) -> Void)?

    private var isInSendMode = false
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initializeComponents()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func initializeComponents() {
        setupViews()
        setupLayout()
    }
    
    private func updateMicButtonAppearance(hasText: Bool) {
        guard hasText != isInSendMode else { return }
        isInSendMode = hasText

        if hasText {
            // режим отправки
            micButton.setImage(UIImage(systemName: "paperplane.fill"), for: .normal)
            micButton.tintColor = .systemBlue
        } else {
            // режим микрофона
            micButton.setImage(UIImage(systemName: "mic"), for: .normal)
            micButton.tintColor = .systemBlue
        }
        
    }
    
    private func setupViews() {
        backgroundColor = UIColor(
            red: 246/255,
            green: 246/255,
            blue: 246/255,
            alpha: 1
        )
        
        layer.cornerRadius = 16.5
        layer.masksToBounds = true
        
        stackView.axis = .horizontal
        stackView.alignment = .bottom
        stackView.spacing = 8
        addSubview(stackView)
        
        attachButton.setImage(UIImage(systemName: "paperclip"), for: .normal)
        attachButton.tintColor = .systemGray
        attachButton.addTarget(self, action: #selector(handleAttachTap), for: .touchUpInside)
        stackView.addArrangedSubview(attachButton)
        
        textContainerView.backgroundColor = .white
        textContainerView.layer.cornerRadius = 18
        textContainerView.layer.borderWidth = 1
        textContainerView.layer.borderColor = UIColor.tertiaryLabel.cgColor
        textContainerView.clipsToBounds = true
        stackView.addArrangedSubview(textContainerView)
        
        textView.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        textView.isScrollEnabled = false
        textView.backgroundColor = .clear
        textView.delegate = self
        textView.textContainerInset = UIEdgeInsets(top: 6, left: 8, bottom: 6, right: 8)
        textView.textContainer.lineFragmentPadding = 0
        textView.layer.borderWidth = 1
        textView.layer.borderColor = UIColor.secondaryLabel.cgColor
        textContainerView.addSubview(textView)
        
        placeholderLabel.text = "Message"
        placeholderLabel.textColor = .placeholderText
        placeholderLabel.font = UIFont.systemFont(ofSize: 17, weight: .regular)
        textContainerView.addSubview(placeholderLabel)
        
        micButton.setImage(UIImage(systemName: "mic"), for: .normal)
        micButton.tintColor = .secondaryLabel
        micButton.backgroundColor = .clear
        micButton.layer.cornerRadius = 18
        micButton.clipsToBounds = true
        stackView.addArrangedSubview(micButton)
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleMicLongPress(_:)))
        longPress.minimumPressDuration = 0.2
        micButton.addGestureRecognizer(longPress)
        
        micButton.addTarget(self, action: #selector(handleSendTap), for: .touchUpInside)
    }
    
    private func setupLayout() {
        stackView.translatesAutoresizingMaskIntoConstraints = false
        textContainerView.translatesAutoresizingMaskIntoConstraints = false
        textView.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        attachButton.translatesAutoresizingMaskIntoConstraints = false
        micButton.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            
            attachButton.widthAnchor.constraint(equalToConstant: 28),
            
            micButton.widthAnchor.constraint(equalToConstant: 36),
            micButton.heightAnchor.constraint(equalToConstant: 36),
            
            textView.topAnchor.constraint(equalTo: textContainerView.topAnchor),
            textView.leadingAnchor.constraint(equalTo: textContainerView.leadingAnchor),
            textView.trailingAnchor.constraint(equalTo: textContainerView.trailingAnchor),
            textView.bottomAnchor.constraint(equalTo: textContainerView.bottomAnchor),
            
            placeholderLabel.leadingAnchor.constraint(equalTo: textContainerView.leadingAnchor, constant: 12),
            placeholderLabel.centerYAnchor.constraint(equalTo: textContainerView.centerYAnchor)
        ])
        
        textViewHeightConstraint = textView.heightAnchor.constraint(equalToConstant: minHeight)
        textViewHeightConstraint.isActive = true
    }
    
    func textViewDidChange(_ textView: UITextView) {
        let hasText = !(textView.text ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty

        updateMicButtonAppearance(hasText: hasText)
        
        let size = CGSize(width: textView.bounds.width, height: .greatestFiniteMagnitude)
        let newSize = textView.sizeThatFits(size)

        let clampedHeight = min(max(newSize.height, minHeight), maxHeight)
        textViewHeightConstraint.constant = clampedHeight

        textView.isScrollEnabled = newSize.height > maxHeight
        placeholderLabel.isHidden = !textView.text.isEmpty

        setNeedsLayout()
        layoutIfNeeded()
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        placeholderLabel.isHidden = !textView.text.isEmpty
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        placeholderLabel.isHidden = !textView.text.isEmpty
    }
    
    @objc private func handleSendTap() {
        let rawText = textView.text ?? ""
        let text = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        onSendTapped?(text)

        textView.text = ""
        textViewDidChange(textView)
    }
    
    @objc private func handleMicLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard !isInSendMode else { return }
        
        switch gesture.state {
        case .began:
            // Начали запись
            recordingStartDate = Date()
            startRecordingUI()
            onVoiceRecordingStart?()
            
        case .ended, .cancelled, .failed:
            let duration = Date().timeIntervalSince(recordingStartDate ?? Date())
            stopRecordingUI()
            
            // Если держали меньше секунды --> ошибка + вибрация
            if duration < 1.0 {
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.error)
            }
            
            onVoiceRecordingFinish?(duration)
            
        default:
            break
        }
    }

    @objc private func handleAttachTap() {
        onAttachTapped?()
    }
    
    private func startRecordingUI() {
        UIView.animate(withDuration: 0.15) {
            self.micButton.backgroundColor = .systemBlue
            self.micButton.setImage(UIImage(systemName: "mic.fill"), for: .normal)
            self.micButton.transform = CGAffineTransform(scaleX: 1.15, y: 1.15)
        }
    }
    
    private func stopRecordingUI() {
        UIView.animate(withDuration: 0.15) {
            self.micButton.backgroundColor = .clear
            self.micButton.setImage(UIImage(systemName: "mic"), for: .normal)
            self.micButton.transform = .identity
        }
    }
}
