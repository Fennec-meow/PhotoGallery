import UIKit

class BasePhotoViewController: UIViewController {
    
    // MARK: - Override
    
    var isNew: Bool? { nil }
    var isPopular: Bool? { nil }
    
    // MARK: - State
    
    private enum State {
        case loading
        case data
        case noInternet
    }
    
    private var state: State = .loading {
        didSet {
            updateState()
        }
    }
    
    // MARK: - Private Property
    
    private var photos: [Photo] = []
    
    private var page = 1
    private var isLoading = false
    private var hasMore = true
    
    // MARK: - UI
    
    private lazy var ui: UI = {
        let ui = createUI()
        layout(ui)
        return ui
    }()
    
    private let refreshControl = UIRefreshControl()
    
    private lazy var emptyView: EmptyStateView = {
        let view = EmptyStateView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        
        view.retryAction = { [weak self] in
            self?.loadPhotos(reset: true)
        }
        
        return view
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        _ = ui
        
        setupRefresh()
        updateState()
        loadPhotos(reset: true)
    }
}

// MARK: - Private Methods

private extension BasePhotoViewController {
    
    func setupRefresh() {
        
        refreshControl.addTarget(
            self,
            action: #selector(refresh),
            for: .valueChanged
        )
        ui.collectionView.refreshControl = refreshControl
    }
    
    @objc
    func refresh() {
        loadPhotos(reset: true)
    }
    
    func updateState() {
        
        switch state {
        case .loading:
            emptyView.isHidden = true
            ui.collectionView.isHidden = true
            
            ui.activityIndicator.startAnimating()
            ui.footerIndicator.stopAnimating()
            
        case .data:
            emptyView.isHidden = true
            ui.collectionView.isHidden = false
            
            ui.activityIndicator.stopAnimating()
            ui.footerIndicator.stopAnimating()
            
        case .noInternet:
            emptyView.isHidden = false
            ui.collectionView.isHidden = true
            
            ui.activityIndicator.stopAnimating()
            ui.footerIndicator.stopAnimating()
        }
    }
    
    // MARK: - Loading
    
    func loadPhotos(reset: Bool) {
        
        guard !isLoading else { return }
        
        isLoading = true
        
        if reset {
            state = .loading
            page = 1
            hasMore = true
            photos.removeAll()
            ui.collectionView.reloadData()
            
        } else {
            ui.footerIndicator.startAnimating()
        }
        
        PhotoService.shared.fetchPhotos(
            page: page,
            new: isNew,
            popular: isPopular
        ) { [weak self] result in
            
            guard let self else { return }
            
            self.isLoading = false
            self.refreshControl.endRefreshing()
            
            self.ui.activityIndicator.stopAnimating()
            self.ui.footerIndicator.stopAnimating()
            
            switch result {
                
            case .success(let response):
                let newPhotos = response.members
                self.photos.append(contentsOf: newPhotos)
                
                if !newPhotos.isEmpty {
                    self.page += 1
                }
                self.hasMore = self.photos.count < response.totalItems
                self.state = .data
                self.ui.collectionView.reloadData()
                
            case .failure(let error):
                print(error)
                
                if let urlError = error as? URLError {
                    print("URL ERROR:", urlError.code)
                    self.state = .noInternet
                    
                } else {
                    self.ui.collectionView.isHidden = false
                }
            }
        }
    }
}

// MARK: - UI Setup

private extension BasePhotoViewController {
    
    struct UI {
        let collectionView: UICollectionView
        let activityIndicator: UIActivityIndicatorView
        let footerIndicator: UIActivityIndicatorView
    }
    
    func createUI() -> UI {
        view.backgroundColor = .ypWhite
        
        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 12
        let width = (UIScreen.main.bounds.width - spacing * 3) / 2
        
        layout.itemSize = CGSize(width: width, height: width)
        layout.minimumLineSpacing = spacing
        layout.minimumInteritemSpacing = spacing
        
        layout.sectionInset = UIEdgeInsets(
            top: spacing,
            left: spacing,
            bottom: spacing,
            right: spacing
        )
        
        let collectionView = UICollectionView(
            frame: .zero,
            collectionViewLayout: layout
        )
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .ypWhite
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(PhotoCell.self, forCellWithReuseIdentifier: PhotoCell.identifier)
        
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        let footerIndicator = UIActivityIndicatorView(style: .medium)
        footerIndicator.translatesAutoresizingMaskIntoConstraints = false
        footerIndicator.hidesWhenStopped = true
        
        return UI(
            collectionView: collectionView,
            activityIndicator: activityIndicator,
            footerIndicator: footerIndicator
        )
    }
    
    func layout(_ ui: UI) {
        
        view.addSubview(ui.collectionView)
        view.addSubview(ui.activityIndicator)
        view.addSubview(ui.footerIndicator)
        view.addSubview(emptyView)
        
        NSLayoutConstraint.activate([
            
            ui.collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            ui.collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            ui.collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            ui.collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            ui.activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            ui.activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            ui.footerIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            ui.footerIndicator.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            
            emptyView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            emptyView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            emptyView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

// MARK: - UICollectionViewDataSource

extension BasePhotoViewController: UICollectionViewDataSource {
    
    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        
        photos.count
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PhotoCell.identifier,
            for: indexPath
        ) as? PhotoCell
        else {
            return UICollectionViewCell()
        }
        
        let photo = photos[indexPath.item]
        cell.configure(with: photo)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension BasePhotoViewController: UICollectionViewDelegate {
    
    func collectionView(
        _ collectionView: UICollectionView,
        didSelectItemAt indexPath: IndexPath
    ) {
        
        let controller = DetailedInfoViewController(
            photo: photos[indexPath.item]
        )
        
        navigationController?.pushViewController(
            controller,
            animated: true
        )
    }
    
    func scrollViewDidScroll(
        _ scrollView: UIScrollView
    ) {
        
        guard hasMore else { return }
        guard !isLoading else { return }
        
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        let visibleHeight = scrollView.frame.height
        
        if offsetY > contentHeight - visibleHeight - 100 {
            print("LOAD NEXT PAGE")
            loadPhotos(reset: false)
        }
    }
}
