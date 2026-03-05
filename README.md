# Gallery App

iOS app that displays a photo feed with a favorites tab and a photo details screen.  
Built with UIKit + MVVM. Uses Kingfisher for image loading and Core Data for favorites persistence.

## Features
- Browse photos feed
- Like / unlike photos
- Favorites screen (liked photos only)
- Photo details screen with swipe navigation

## Tech Stack
- UIKit
- MVVM
- Core Data
- Kingfisher

## Screenshots
<p float="left">
  <img src="Screenshots/main.png" width="280" />
  <img src="Screenshots/details.png" width="280" />
</p>

## How to Run
1. Open `Gallery App.xcodeproj` in Xcode.
2. Create `Config.plist`
3. Open `Config.plist` and set:
   - `UNSPLASH_ACCESS_KEY` = your key
4. Select a simulator (or a real device).
5. Run the project (⌘R).

## Notes
- Localization strings are stored in `Localizable.strings`.
- Image loading is handled by Kingfisher.
