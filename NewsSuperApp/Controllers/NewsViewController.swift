import UIKit

class NewsViewController: UIViewController {
    
    private var tableView: UITableView!
    private var searchBar: UISearchBar!
    private var activityIndicator: UIActivityIndicatorView!
    private var emptyStateLabel: UILabel!
    
    private var articles: [Article] = []
    private var filteredArticles: [Article] = []
    private var isSearching = false
    private let refreshControl = UIRefreshControl()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        createUI()
        setupUI()
        setupTableView()
        setupSearchBar()
        setupRefreshControl()
        
        lastLanguage = AppSettings.shared.language.rawValue
        lastRegion = AppSettings.shared.region.rawValue
        
        fetchNews()
    }
    
    private func createUI() {
        view.backgroundColor = .systemBackground
        
        searchBar = UISearchBar()
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(searchBar)
        
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        
        emptyStateLabel = UILabel()
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyStateLabel)
        
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            emptyStateLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    private var lastLanguage: String = ""
    private var lastRegion: String = ""
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let selectedIndexPath = tableView.indexPathForSelectedRow {
            tableView.deselectRow(at: selectedIndexPath, animated: true)
        }
        
        let currentLanguage = AppSettings.shared.language.rawValue
        let currentRegion = AppSettings.shared.region.rawValue
        
        if !lastLanguage.isEmpty && (lastLanguage != currentLanguage || lastRegion != currentRegion) {
            lastLanguage = currentLanguage
            lastRegion = currentRegion
            fetchNews()
        }
    }
    
    private var isShowingSaved = false
    
    private func setupUI() {
        title = "News"
        navigationController?.navigationBar.prefersLargeTitles = true
        
        emptyStateLabel.text = "No news found.\nTry searching for something else."
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.numberOfLines = 0
        emptyStateLabel.isHidden = true
        
        activityIndicator.hidesWhenStopped = true
        
        let savedButton = UIBarButtonItem(image: UIImage(systemName: "bookmark.fill"), style: .plain, target: self, action: #selector(toggleSavedArticles))
        let refreshButton = UIBarButtonItem(barButtonSystemItem: .refresh, target: self, action: #selector(refreshNews))
        navigationItem.rightBarButtonItems = [refreshButton, savedButton]
    }
    
    @objc private func toggleSavedArticles() {
        isShowingSaved.toggle()
        
        if isShowingSaved {
            title = "Saved Articles"
            let savedArticles = DataManager.shared.getSavedArticles()
            filteredArticles = savedArticles
            articles = savedArticles
            tableView.reloadData()
            updateEmptyState()
            emptyStateLabel.text = "No saved articles.\nSwipe left on any article to save it."
            navigationItem.rightBarButtonItems?[1].image = UIImage(systemName: "newspaper.fill")
        } else {
            title = "News"
            emptyStateLabel.text = "No news found.\nTry searching for something else."
            navigationItem.rightBarButtonItems?[1].image = UIImage(systemName: "bookmark.fill")
            fetchNews()
        }
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        tableView.separatorStyle = .singleLine
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "NewsCell")
    }
    
    private func setupSearchBar() {
        searchBar.delegate = self
        searchBar.placeholder = "Search news..."
        searchBar.searchBarStyle = .minimal
    }
    
    private func setupRefreshControl() {
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(refreshNews), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }
    
    private func fetchNews() {
        showLoading(true)
        emptyStateLabel.isHidden = true
        
        NetworkManager.shared.fetchLatestNews { [weak self] result in
            guard let self = self else { return }
            self.showLoading(false)
            self.refreshControl.endRefreshing()
            
            switch result {
            case .success(let articles):
                self.articles = articles
                self.filteredArticles = articles
                self.tableView.reloadData()
                self.updateEmptyState()
                
            case .failure(let error):
                self.showError(error.localizedDescription)
                self.updateEmptyState()
            }
        }
    }
    
    private func searchNews(query: String) {
        showLoading(true)
        emptyStateLabel.isHidden = true
        
        NetworkManager.shared.searchNews(query: query) { [weak self] result in
            guard let self = self else { return }
            self.showLoading(false)
            
            switch result {
            case .success(let articles):
                self.filteredArticles = articles
                self.tableView.reloadData()
                self.updateEmptyState()
                
            case .failure(let error):
                self.showError(error.localizedDescription)
                self.updateEmptyState()
            }
        }
    }
    
    private func showLoading(_ show: Bool) {
        if show {
            activityIndicator.startAnimating()
            tableView.alpha = 0.5
            tableView.isHidden = false
            emptyStateLabel.isHidden = true
        } else {
            activityIndicator.stopAnimating()
            tableView.alpha = 1.0
        }
    }
    
    private func updateEmptyState() {
        let isEmpty = filteredArticles.isEmpty
        emptyStateLabel.isHidden = !isEmpty
        tableView.isHidden = isEmpty
    }
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.fetchNews()
        })
        present(alert, animated: true)
    }
    
    @objc private func refreshNews() {
        if isSearching, let query = searchBar.text, !query.isEmpty {
            searchNews(query: query)
        } else {
            fetchNews()
        }
    }
    
    private func showArticleDetail(_ article: Article) {
        let detailVC = ArticleDetailViewController()
        detailVC.article = article
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

extension NewsViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredArticles.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let article = filteredArticles[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "NewsCell", for: indexPath)
        
        var content = cell.defaultContentConfiguration()
        content.text = article.title
        content.textProperties.numberOfLines = 2
        content.textProperties.font = .boldSystemFont(ofSize: 15)
        content.secondaryText = article.safeDescription
        content.secondaryTextProperties.numberOfLines = 2
        content.secondaryTextProperties.color = .secondaryLabel
        content.image = UIImage(systemName: "newspaper.fill")
        content.imageProperties.tintColor = .systemBlue
        content.imageProperties.maximumSize = CGSize(width: 60, height: 60)
        content.imageProperties.cornerRadius = 8
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        
        if let imageURL = article.image, !imageURL.isEmpty {
            loadCellImage(for: cell, from: imageURL, at: indexPath)
        }
        
        return cell
    }
    
    private func loadCellImage(for cell: UITableViewCell, from urlString: String, at indexPath: IndexPath) {
        if let cachedData = ImageCache.shared.getImage(forKey: urlString),
           let image = UIImage(data: cachedData) {
            updateCellImage(cell, with: image, at: indexPath)
            return
        }
        
        NetworkManager.shared.downloadImage(from: urlString) { [weak self] data in
            guard let self = self,
                  let data = data,
                  let image = UIImage(data: data) else { return }
            
            ImageCache.shared.setImage(data, forKey: urlString)
            
            if let visibleIndexPaths = self.tableView.indexPathsForVisibleRows,
               visibleIndexPaths.contains(indexPath) {
                if let currentCell = self.tableView.cellForRow(at: indexPath) {
                    self.updateCellImage(currentCell, with: image, at: indexPath)
                }
            }
        }
    }
    
    private func updateCellImage(_ cell: UITableViewCell, with image: UIImage, at indexPath: IndexPath) {
        guard var content = cell.contentConfiguration as? UIListContentConfiguration else { return }
        content.image = image
        content.imageProperties.maximumSize = CGSize(width: 60, height: 60)
        content.imageProperties.cornerRadius = 8
        cell.contentConfiguration = content
    }
}

extension NewsViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let article = filteredArticles[indexPath.row]
        showArticleDetail(article)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let article = filteredArticles[indexPath.row]
        
        if isShowingSaved {
            let removeAction = UIContextualAction(style: .destructive, title: "Remove") { [weak self] _, _, completion in
                DataManager.shared.removeArticle(withId: article.id)
                self?.filteredArticles.remove(at: indexPath.row)
                self?.articles = self?.filteredArticles ?? []
                tableView.deleteRows(at: [indexPath], with: .automatic)
                self?.updateEmptyState()
                self?.showToast(message: "Article removed")
                completion(true)
            }
            removeAction.image = UIImage(systemName: "trash.fill")
            return UISwipeActionsConfiguration(actions: [removeAction])
        } else {
            let saveAction = UIContextualAction(style: .normal, title: "Save") { [weak self] _, _, completion in
                DataManager.shared.saveArticle(article)
                self?.showToast(message: "Article saved!")
                completion(true)
            }
            saveAction.backgroundColor = .systemBlue
            saveAction.image = UIImage(systemName: "bookmark.fill")
            return UISwipeActionsConfiguration(actions: [saveAction])
        }
    }
    
    private func showToast(message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            alert.dismiss(animated: true)
        }
    }
}

extension NewsViewController: UISearchBarDelegate {
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let query = searchBar.text, !query.isEmpty else { return }
        isSearching = true
        searchNews(query: query)
        searchBar.resignFirstResponder()
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            isSearching = false
            filteredArticles = articles
            tableView.reloadData()
            updateEmptyState()
        }
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        isSearching = false
        searchBar.text = ""
        filteredArticles = articles
        tableView.reloadData()
        updateEmptyState()
        searchBar.resignFirstResponder()
    }
    
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.showsCancelButton = true
    }
    
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.showsCancelButton = false
    }
}
