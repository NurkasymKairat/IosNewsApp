import UIKit

class SettingsViewController: UITableViewController {
    
    private enum Section: Int, CaseIterable {
        case newsSettings
        case appSettings
        case about
        case danger
        
        var title: String {
            switch self {
            case .newsSettings: return "News Settings"
            case .appSettings: return "App Settings"
            case .about: return "About"
            case .danger: return ""
            }
        }
        
        var rowCount: Int {
            switch self {
            case .newsSettings: return 2
            case .appSettings: return 2
            case .about: return 2
            case .danger: return 1
            }
        }
    }
    
    private let settings = AppSettings.shared
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }
    
    private func setupUI() {
        title = "Settings"
        navigationController?.navigationBar.prefersLargeTitles = true
        
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "SettingsCell")
        tableView.register(SwitchTableViewCell.self, forCellReuseIdentifier: "SwitchCell")
    }
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        return Section.allCases.count
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return Section(rawValue: section)?.rowCount ?? 0
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return Section(rawValue: section)?.title
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let section = Section(rawValue: indexPath.section) else {
            return UITableViewCell()
        }
        
        switch section {
        case .newsSettings:
            return configureNewsSettingsCell(for: indexPath)
        case .appSettings:
            return configureAppSettingsCell(for: indexPath)
        case .about:
            return configureAboutCell(for: indexPath)
        case .danger:
            return configureDangerCell(for: indexPath)
        }
    }
    
    private func configureNewsSettingsCell(for indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SettingsCell", for: indexPath)
        cell.accessoryType = .disclosureIndicator
        
        var content = cell.defaultContentConfiguration()
        
        if indexPath.row == 0 {
            content.text = "Language"
            content.secondaryText = settings.language.displayName
            content.image = UIImage(systemName: "globe")
        } else {
            content.text = "Region"
            content.secondaryText = "\(settings.region.flagEmoji) \(settings.region.displayName)"
            content.image = UIImage(systemName: "map")
        }
        
        cell.contentConfiguration = content
        return cell
    }
    
    private func configureAppSettingsCell(for indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SwitchCell", for: indexPath) as! SwitchTableViewCell
        
        if indexPath.row == 0 {
            cell.configure(
                title: "Dark Mode",
                icon: UIImage(systemName: "moon.fill"),
                isOn: settings.isDarkModeEnabled
            ) { [weak self] isOn in
                self?.settings.isDarkModeEnabled = isOn
                self?.updateAppearance()
            }
        } else {
            cell.configure(
                title: "Notifications",
                icon: UIImage(systemName: "bell.fill"),
                isOn: settings.isNotificationsEnabled
            ) { [weak self] isOn in
                self?.settings.isNotificationsEnabled = isOn
            }
        }
        
        return cell
    }
    
    private func configureAboutCell(for indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SettingsCell", for: indexPath)
        cell.accessoryType = .none
        cell.selectionStyle = .none
        
        var content = cell.defaultContentConfiguration()
        
        if indexPath.row == 0 {
            content.text = "Version"
            content.secondaryText = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
            content.image = UIImage(systemName: "info.circle")
        } else {
            content.text = "Developer"
            content.secondaryText = "NewsSuperApp Team"
            content.image = UIImage(systemName: "person.fill")
        }
        
        cell.contentConfiguration = content
        return cell
    }
    
    private func configureDangerCell(for indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SettingsCell", for: indexPath)
        cell.accessoryType = .none
        
        var content = cell.defaultContentConfiguration()
        content.text = "Clear All Data"
        content.image = UIImage(systemName: "trash.fill")
        content.textProperties.color = .systemRed
        content.imageProperties.tintColor = .systemRed
        
        cell.contentConfiguration = content
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        guard let section = Section(rawValue: indexPath.section) else { return }
        
        switch section {
        case .newsSettings:
            if indexPath.row == 0 {
                showLanguagePicker()
            } else {
                showRegionPicker()
            }
        case .danger:
            showClearDataAlert()
        default:
            break
        }
    }
    
    private func showLanguagePicker() {
        let alert = UIAlertController(title: "Select Language", message: nil, preferredStyle: .actionSheet)
        
        for language in NewsLanguage.allCases {
            let action = UIAlertAction(title: language.displayName, style: .default) { [weak self] _ in
                self?.settings.language = language
                self?.tableView.reloadData()
            }
            
            if language == settings.language {
                action.setValue(true, forKey: "checked")
            }
            
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = tableView
            popover.sourceRect = tableView.rectForRow(at: IndexPath(row: 0, section: 0))
        }
        
        present(alert, animated: true)
    }
    
    private func showRegionPicker() {
        let alert = UIAlertController(title: "Select Region", message: nil, preferredStyle: .actionSheet)
        
        for region in NewsRegion.allCases {
            let action = UIAlertAction(title: "\(region.flagEmoji) \(region.displayName)", style: .default) { [weak self] _ in
                self?.settings.region = region
                self?.tableView.reloadData()
            }
            
            if region == settings.region {
                action.setValue(true, forKey: "checked")
            }
            
            alert.addAction(action)
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        if let popover = alert.popoverPresentationController {
            popover.sourceView = tableView
            popover.sourceRect = tableView.rectForRow(at: IndexPath(row: 1, section: 0))
        }
        
        present(alert, animated: true)
    }
    
    private func showClearDataAlert() {
        let alert = UIAlertController(
            title: "Clear All Data",
            message: "This will delete all notes, saved articles, and reset settings to defaults. This action cannot be undone.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Clear", style: .destructive) { [weak self] _ in
            DataManager.shared.clearAllData()
            self?.tableView.reloadData()
            self?.updateAppearance()
            self?.showToast(message: "All data cleared")
        })
        
        present(alert, animated: true)
    }
    
    private func updateAppearance() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            for window in windowScene.windows {
                window.overrideUserInterfaceStyle = settings.isDarkModeEnabled ? .dark : .light
            }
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

@MainActor
class SwitchTableViewCell: UITableViewCell {
    
    private let switchControl = UISwitch()
    private var onToggle: (@MainActor (Bool) -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupSwitch()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSwitch()
    }
    
    private func setupSwitch() {
        switchControl.addTarget(self, action: #selector(switchChanged), for: .valueChanged)
        accessoryView = switchControl
        selectionStyle = .none
    }
    
    func configure(title: String, icon: UIImage?, isOn: Bool, onToggle: @escaping @MainActor (Bool) -> Void) {
        var content = defaultContentConfiguration()
        content.text = title
        content.image = icon
        contentConfiguration = content
        
        switchControl.isOn = isOn
        self.onToggle = onToggle
    }
    
    @objc private func switchChanged() {
        onToggle?(switchControl.isOn)
    }
}
