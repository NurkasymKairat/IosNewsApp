# NewsSuperApp

A modern iOS News application built with Swift and UIKit using the MVC architecture pattern.

## Features

### 📰 News Screen
- Browse latest news articles from around the world
- Search for specific news topics
- Pull-to-refresh for latest updates
- Save articles for later reading
- Swipe to bookmark articles
- View full article details with images

### 📝 Notes Screen
- Create and manage personal notes
- Edit and update existing notes
- Search through your notes
- Swipe to delete notes
- Character count indicator
- Automatic timestamp tracking

### ⚙️ Settings Screen
- **Language Selection**: Choose from 12+ languages for news content
  - English, Russian, German, French, Spanish, Italian, Portuguese, Chinese, Japanese, Korean, Arabic, Hindi
- **Region Selection**: Select news region from 15+ countries
  - USA, Russia, UK, Germany, France, Spain, Italy, Brazil, China, Japan, South Korea, UAE, India, Australia, Canada
- **Dark Mode**: Toggle dark/light theme
- **Notifications**: Enable/disable notifications
- **Clear Data**: Reset all saved data

## Architecture

The app follows the **MVC (Model-View-Controller)** pattern:

```
NewsSuperApp/
├── Models/
│   ├── Article.swift          # News article model
│   ├── Note.swift             # User note model
│   └── AppSettings.swift      # App settings with UserDefaults
├── Views/
│   ├── NewsTableViewCell.swift/.xib
│   └── NoteTableViewCell.swift/.xib
├── Controllers/
│   ├── NewsViewController.swift
│   ├── ArticleDetailViewController.swift
│   ├── NotesViewController.swift
│   ├── NoteDetailViewController.swift
│   └── SettingsViewController.swift
├── Services/
│   ├── NetworkManager.swift   # API integration
│   └── DataManager.swift      # Data persistence
├── Base.lproj/
│   ├── Main.storyboard        # Main UI
│   └── LaunchScreen.storyboard
├── AppDelegate.swift
└── SceneDelegate.swift
```

## Setup Instructions

### 1. Get Currents API Key

1. Go to [Currents API](https://currentsapi.services/)
2. Sign up for a free account
3. Get your API key from the dashboard

### 2. Configure API Key

Open `NewsSuperApp/Services/NetworkManager.swift` and replace the placeholder:

```swift
private let apiKey = "YOUR_API_KEY_HERE"
```

With your actual API key:

```swift
private let apiKey = "your_actual_api_key"
```

### 3. Build and Run

1. Open `NewsSuperApp.xcodeproj` in Xcode
2. Select your target device or simulator
3. Press `Cmd + R` to build and run

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.0+

## Key Technologies

- **UIKit** with Storyboard
- **UITableView** with custom cells
- **UINavigationController** for navigation
- **UITabBarController** for tab-based navigation
- **URLSession** for API calls
- **JSON Codable** for parsing
- **UserDefaults** for data persistence
- **Auto Layout** for responsive UI
- **SafariServices** for in-app web browsing

## API Integration

The app uses [Currents API](https://currentsapi.services/) for fetching news:

- `GET /v1/latest-news` - Fetch latest news
- `GET /v1/search` - Search news by keywords

### Supported Parameters:
- `language` - Filter by language
- `country` - Filter by country/region
- `keywords` - Search keywords

## Data Persistence

- **UserDefaults** stores:
  - User notes (JSON encoded)
  - Saved articles (JSON encoded)
  - App settings (language, region, theme)

## Screenshots

The app features:
- Clean, modern UI design
- Support for both light and dark modes
- Responsive layouts for all iPhone sizes
- Intuitive navigation with tab bar

## License

This project is created for educational purposes.

## Author

NewsSuperApp Team - 2025

