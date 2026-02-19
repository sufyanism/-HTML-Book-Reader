
# HTML Viewer – Flutter Book Reader App
A modern Flutter HTML Book Reader powered by GetX, designed to read HTML-based books directly from GitHub repositories with offline caching, reader customization, authentication, and library management.

## Features
Authentication
- Google Sign-In
- Facebook Login
- Guest Mode
- Persistent login session using GetStorage

## Book Library
- Fetch books dynamically from GitHub repository
- Recursive directory scanning
- Index-based book ordering (JSON/YAML supported)
- Favorite books system
- Reading progress tracking
- Reading history

## HTML Reader
- Safe HTML rendering
- Offline caching
- Image path auto-fix
- Table of Contents generation
- Chapter navigation
- Bookmark support

## Reader Customization
- Adjustable font size
- Font family switching
- Line height & margins
- Multiple reader themes: Day, Night, Sepia, OLED, Ocean, Dark Green
- Auto theme detection
- Paged reading mode

## Search & Filters
- Search by title or author
- Filters: All Books, Favorites, Unread, In Progress, Completed, A→Z / Z→A

## Offline Support
- HTML caching
- Library persistence
- Reader settings saved locally

## Tech Stack
- Flutter
- GetX (State Management & Navigation)
- GetStorage (Local persistence)
- InAppWebView (HTML rendering)
- Google Sign-In
- Facebook Auth
- GitHub REST API
- HTML Parser

## Getting Started
1. Clone Repository
   git clone <your-repo-url>
   cd html_viewer

2. Install Dependencies
   flutter pub get

3. Run App
   flutter run

## Supported Platforms
- Android
- iOS
- Web (limited WebView support)

## Architecture
GetX MVC Pattern
Controllers → Business Logic
Views → UI
Services → API Layer
Models → Data Structure


## About Me 
✨ I’m **Sufyan bin Uzayr**, an open-source developer passionate about building and sharing meaningful projects.
You can learn more about me and my work at [sufyanism.com](https://sufyanism.com/) or connect with me on [Linkedin](https://www.linkedin.com/in/sufyanism)

## Your all-in-one learning hub! 
🚀 Explore courses and resources in coding, tech, and development at **zeba.academy** and **code.zeba.academy**. Empower yourself with practical skills through curated tutorials, real-world projects, and hands-on experience. Level up your tech game today! 💻✨

**Zeba Academy**  is a learning platform dedicated to **coding**, **technology**, and **development**.  
➡ Visit our main site: [zeba.academy](https://zeba.academy)   </br>
➡ Explore hands-on courses and resources at: [code.zeba.academy](https://code.zeba.academy)   </br>
➡ Check out our YouTube for more tutorials: [zeba.academy](https://www.youtube.com/@zeba.academy)  </br>
➡ Follow us on Instagram: [zeba.academy](https://www.instagram.com/zeba.academy/)  </br>

**Thank you for visiting!**
