import UIKit

// MARK: - 접근성 적용 캐러셀 컨테이너 뷰
class AccessibleCarouselContainerView: UIView {

    var cards: [PaymentCard] = []
    var currentIndex: Int = 0 {
        didSet {
            updateAccessibilityValue()
            onIndexChanged?(currentIndex)
        }
    }
    var onIndexChanged: ((Int) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupAccessibility()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupAccessibility()
    }

    private func setupAccessibility() {
        isAccessibilityElement = true
        accessibilityLabel = "결제 카드 선택"
        accessibilityTraits = .adjustable
    }

    func updateAccessibilityValue() {
        guard cards.indices.contains(currentIndex) else { return }
        let card = cards[currentIndex]
        accessibilityValue = "\(card.cardName) \(card.cardNumber)"
    }

    override func accessibilityIncrement() {
        guard currentIndex < cards.count - 1 else { return }
        currentIndex += 1
    }

    override func accessibilityDecrement() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
    }
}

// MARK: - 접근성 적용 캐러셀 ViewController
class AccessibleCarouselViewController: UIViewController {

    private let cards: [PaymentCard] = [
        PaymentCard(cardName: "삼성카드", cardNumber: "**** 1234"),
        PaymentCard(cardName: "현대카드", cardNumber: "**** 5678"),
        PaymentCard(cardName: "신한카드", cardNumber: "**** 9012"),
        PaymentCard(cardName: "롯데카드", cardNumber: "**** 3456"),
        PaymentCard(cardName: "국민카드", cardNumber: "**** 7890")
    ]

    private var carouselContainer: AccessibleCarouselContainerView!
    private var collectionView: UICollectionView!
    private let cellIdentifier = "AccessibleCardCell"
    private var currentIndex: Int = 0

    private let confirmButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("확인", for: .normal)
        button.titleLabel?.font = .boldSystemFont(ofSize: 18)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupCarouselContainer()
        setupCollectionView()
        setupConfirmButton()
    }

    private func setupCarouselContainer() {
        carouselContainer = AccessibleCarouselContainerView()
        carouselContainer.translatesAutoresizingMaskIntoConstraints = false
        carouselContainer.cards = cards
        carouselContainer.updateAccessibilityValue()

        carouselContainer.onIndexChanged = { [weak self] index in
            self?.scrollToIndex(index, animated: true)
            self?.currentIndex = index
        }

        view.addSubview(carouselContainer)

        NSLayoutConstraint.activate([
            carouselContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            carouselContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            carouselContainer.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            carouselContainer.heightAnchor.constraint(equalToConstant: 180)
        ])
    }

    private func setupCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 16

        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.decelerationRate = .fast
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(AccessibleCardCell.self, forCellWithReuseIdentifier: cellIdentifier)

        carouselContainer.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.leadingAnchor.constraint(equalTo: carouselContainer.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: carouselContainer.trailingAnchor),
            collectionView.topAnchor.constraint(equalTo: carouselContainer.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: carouselContainer.bottomAnchor)
        ])
    }

    private func setupConfirmButton() {
        view.addSubview(confirmButton)
        confirmButton.addTarget(self, action: #selector(confirmButtonTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            confirmButton.topAnchor.constraint(equalTo: carouselContainer.bottomAnchor, constant: 32),
            confirmButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            confirmButton.widthAnchor.constraint(equalToConstant: 200),
            confirmButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    @objc private func confirmButtonTapped() {
        let selectedCard = cards[currentIndex]
        let alert = UIAlertController(
            title: "선택한 결제수단",
            message: "\(selectedCard.cardName) (\(selectedCard.cardNumber))",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "확인", style: .default))
        present(alert, animated: true)
    }

    private func scrollToIndex(_ index: Int, animated: Bool) {
        guard let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout else { return }

        let cellWidth = layout.itemSize.width + layout.minimumLineSpacing
        let inset = collectionView.contentInset.left
        let offsetX = CGFloat(index) * cellWidth - inset

        collectionView.setContentOffset(CGPoint(x: offsetX, y: 0), animated: animated)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        // 좌우 여백 설정 (양옆 카드가 살짝 보이도록)
        let cardWidth: CGFloat = view.bounds.width * 0.7
        let inset = (view.bounds.width - cardWidth) / 2
        collectionView.contentInset = UIEdgeInsets(top: 0, left: inset, bottom: 0, right: inset)

        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.itemSize = CGSize(width: cardWidth, height: 160)
        }
    }
}

// MARK: - UICollectionView DataSource
extension AccessibleCarouselViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return cards.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellIdentifier, for: indexPath) as! AccessibleCardCell
        let card = cards[indexPath.item]
        cell.configure(cardName: card.cardName, cardNumber: card.cardNumber)
        return cell
    }
}

// MARK: - UICollectionView Delegate (스냅 효과)
extension AccessibleCarouselViewController: UICollectionViewDelegate {
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        guard let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout else { return }

        let cellWidth = layout.itemSize.width + layout.minimumLineSpacing
        let inset = collectionView.contentInset.left

        var targetX = targetContentOffset.pointee.x + inset
        let index = round(targetX / cellWidth)
        targetX = index * cellWidth - inset

        targetContentOffset.pointee.x = targetX

        // 현재 인덱스 업데이트
        let newIndex = Int(max(0, min(index, CGFloat(cards.count - 1))))
        currentIndex = newIndex
        carouselContainer.currentIndex = newIndex
    }
}

// MARK: - 접근성 적용 카드 셀
class AccessibleCardCell: UICollectionViewCell {

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBlue
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let cardNameLabel: UILabel = {
        let label = UILabel()
        label.font = .boldSystemFont(ofSize: 20)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let cardNumberLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.textColor = .white.withAlphaComponent(0.8)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.addSubview(cardNameLabel)
        containerView.addSubview(cardNumberLabel)

        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            cardNameLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 24),
            cardNameLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),

            cardNumberLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -24),
            cardNumberLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20)
        ])
    }

    func configure(cardName: String, cardNumber: String) {
        cardNameLabel.text = cardName
        cardNumberLabel.text = cardNumber
    }
}
