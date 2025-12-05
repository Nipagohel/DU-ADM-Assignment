# DU-ADM iOS Assessment

This project demonstrates an iOS app that shows Posts, Favorites, and Comments using:
- MVVM
- RxSwift + RxCocoa
- Dynamic Comments View
- Favorite Tab Sync
- UIKit Programmatic UI

## Features
- Fetch Posts
- Mark Favorite
- Separate Favorites Tab
- Fetch Comments Per Post
- Interactive UI

## API
Uses https://jsonplaceholder.typicode.com/ for mock posts and comments.

## References for API:
1.	Base Url: https://jsonplaceholder.typicode.com
2.	Posts: /posts
3.	Comments: /posts/{post_id}/comments

   ## How to Run
When you clone this project for the first time, Swift Package Manager (SPM) will automatically fetch and resolve all external dependencies.
The resolving time can vary based on system performance, internet speed, Xcode version, and number of packages.

Manual Resolve (Recommended)

If packages do not load automatically, you can manually trigger resolution:

Xcode → File → Packages → Resolve Package Versions

This forces Xcode to fetch all dependencies and update the Package.resolved file.

##  Final Step to Run  
1. Open DU-ADM.xcodeproj in Xcode
2. Run on any simulator

