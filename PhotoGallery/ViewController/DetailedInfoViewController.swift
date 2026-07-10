import UIKit

final class DetailedInfoViewController: UIViewController {
    
    // MARK: Private Property
    
    private lazy var ui: UI = {
        let ui = createUI()
        layout(ui)
        return ui
    }()
    
    private let photo: Photo
    
    // MARK: Constructor
    
    init(photo: Photo) {
        self.photo = photo
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        _ = ui
        
        loadPhoto()
    }
}

// MARK: - Private Methods

private extension DetailedInfoViewController {
    
    func loadPhoto() {
        PhotoService.shared.fetchPhoto(id: photo.id) { [weak self] result in
            
            DispatchQueue.main.async {
                
                guard let self else { return }
                
                switch result {
                case .success(let photo):
                    
                    self.ui.nameLabel.text = photo.name
                    self.ui.authorLabel.text = photo.user?.displayName
                    self.ui.descriptionLabel.text = photo.description
                    self.ui.dateLabel.text = photo.dateCreate?.formattedDate()
                    
                    ImageLoader.shared.loadImage(from: photo.file.fullPath) { image in
                        self.ui.imageView.image = image
                    }
                    
                case .failure(let error):
                    print(error)
                }
            }
        }
    }
}

// MARK: - UI Setup

private extension DetailedInfoViewController {
    struct UI {
        let scrollView: UIScrollView
        let contentView: UIView
        let imageView: UIImageView
        let nameLabel: UILabel
        let authorLabel: UILabel
        let dateLabel: UILabel
        let descriptionLabel: UILabel
    }
    
    func createUI() -> UI {
        view.backgroundColor = .ypWhite
        
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        contentView.addSubview(imageView)
        
        let nameLabel = UILabel()
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = .regular22
        nameLabel.numberOfLines = 0
        nameLabel.textColor = .ypBlack
        contentView.addSubview(nameLabel)
        
        let authorLabel = UILabel()
        authorLabel.translatesAutoresizingMaskIntoConstraints = false
        authorLabel.font = .regular16
        authorLabel.numberOfLines = 0
        authorLabel.textColor = .ypGrey
        contentView.addSubview(authorLabel)
        
        let dateLabel = UILabel()
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.font = .regular12
        dateLabel.textColor = .ypGrey
        contentView.addSubview(dateLabel)
        
        let descriptionLabel = UILabel()
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = .regular16
        descriptionLabel.numberOfLines = 0
        descriptionLabel.textColor = .ypBlack
        contentView.addSubview(descriptionLabel)
        
        return .init(
            scrollView: scrollView,
            contentView: contentView,
            imageView: imageView,
            nameLabel: nameLabel,
            authorLabel: authorLabel,
            dateLabel: dateLabel,
            descriptionLabel: descriptionLabel
        )
    }
    
    func layout(_ ui: UI) {
        
        ui.dateLabel.setContentHuggingPriority(.required, for: .horizontal)
        ui.dateLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        
        NSLayoutConstraint.activate([
            
            ui.scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            ui.scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ui.scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            ui.scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            ui.contentView.topAnchor.constraint(equalTo: ui.scrollView.contentLayoutGuide.topAnchor),
            ui.contentView.bottomAnchor.constraint(equalTo: ui.scrollView.contentLayoutGuide.bottomAnchor),
            ui.contentView.leadingAnchor.constraint(equalTo: ui.scrollView.contentLayoutGuide.leadingAnchor),
            ui.contentView.trailingAnchor.constraint(equalTo: ui.scrollView.contentLayoutGuide.trailingAnchor),
            ui.contentView.widthAnchor.constraint(equalTo: ui.scrollView.frameLayoutGuide.widthAnchor),
            
            ui.imageView.topAnchor.constraint(equalTo: ui.contentView.topAnchor),
            ui.imageView.leadingAnchor.constraint(equalTo: ui.contentView.leadingAnchor),
            ui.imageView.trailingAnchor.constraint(equalTo: ui.contentView.trailingAnchor),
            ui.imageView.heightAnchor.constraint(equalToConstant: 250),
            
            ui.nameLabel.topAnchor.constraint(equalTo: ui.imageView.bottomAnchor, constant: 16),
            ui.nameLabel.leadingAnchor.constraint(equalTo: ui.contentView.leadingAnchor, constant: 16),
            ui.nameLabel.trailingAnchor.constraint(equalTo: ui.dateLabel.leadingAnchor, constant: -8),
            
            ui.dateLabel.centerYAnchor.constraint(equalTo: ui.nameLabel.centerYAnchor),
            ui.dateLabel.trailingAnchor.constraint(equalTo: ui.contentView.trailingAnchor, constant: -16),
            
            ui.authorLabel.topAnchor.constraint(equalTo: ui.nameLabel.bottomAnchor, constant: 8),
            ui.authorLabel.leadingAnchor.constraint(equalTo: ui.contentView.leadingAnchor, constant: 16),
            ui.authorLabel.trailingAnchor.constraint(equalTo: ui.contentView.trailingAnchor, constant: -16),
            
            ui.descriptionLabel.topAnchor.constraint(equalTo: ui.authorLabel.bottomAnchor, constant: 16),
            ui.descriptionLabel.leadingAnchor.constraint(equalTo: ui.contentView.leadingAnchor, constant: 16),
            ui.descriptionLabel.trailingAnchor.constraint(equalTo: ui.contentView.trailingAnchor, constant: -16),
            ui.descriptionLabel.bottomAnchor.constraint(equalTo: ui.contentView.bottomAnchor, constant: -24)
        ])
    }
}
