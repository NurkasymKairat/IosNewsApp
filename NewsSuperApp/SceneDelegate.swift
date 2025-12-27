import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        let window = UIWindow(windowScene: windowScene)
        
        let tabBarController = UITabBarController()
        
        let newsVC = NewsViewController()
        newsVC.title = "News"
        let newsNav = UINavigationController(rootViewController: newsVC)
        newsNav.navigationBar.prefersLargeTitles = true
        newsNav.tabBarItem = UITabBarItem(title: "News", image: UIImage(systemName: "newspaper"), tag: 0)
        
        let notesVC = NotesViewController()
        notesVC.title = "Notes"
        let notesNav = UINavigationController(rootViewController: notesVC)
        notesNav.navigationBar.prefersLargeTitles = true
        notesNav.tabBarItem = UITabBarItem(title: "Notes", image: UIImage(systemName: "note.text"), tag: 1)
        
        let settingsVC = SettingsViewController(style: .insetGrouped)
        settingsVC.title = "Settings"
        let settingsNav = UINavigationController(rootViewController: settingsVC)
        settingsNav.navigationBar.prefersLargeTitles = true
        settingsNav.tabBarItem = UITabBarItem(title: "Settings", image: UIImage(systemName: "gearshape"), tag: 2)
        
        tabBarController.viewControllers = [newsNav, notesNav, settingsNav]
        tabBarController.tabBar.tintColor = .systemBlue
        
        window.rootViewController = tabBarController
        window.makeKeyAndVisible()
        self.window = window
        
        let isDarkMode = AppSettings.shared.isDarkModeEnabled
        window.overrideUserInterfaceStyle = isDarkMode ? .dark : .light
    }

    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {}
    func sceneWillResignActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}
    func sceneDidEnterBackground(_ scene: UIScene) {}
}
