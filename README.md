# Product Explorer App - SE184533
**By: Duong Minh Hoang**

A Flutter mobile application featuring offline-first architecture with data caching, favorites functionality, and advanced filtering capabilities.

## Features

### 1. List Screen (Home Screen)
- Displays products in a scrollable list with images, titles, brands, prices, and ratings
- **Loading State**: Shows CircularProgressIndicator during data fetch
- **Error State**: User-friendly error message with retry button when network fails
- **Offline Support**: Automatically loads cached data when network is unavailable
- **Search Bar**: Real-time search filtering by title, description, or brand
- **Category Filters**: Dynamic category chips generated from fetched data
- **Pull to Refresh**: Swipe down to refresh data from API
- **Navigation**: Tap any product to view details

### 2. Detail Screen
- Displays complete product information including:
  - Image gallery with multiple images (swipeable thumbnails)
  - Title, brand, and category
  - Price with discount percentage badge
  - Star rating
  - Stock availability status
  - Full product description
- **Favorite Toggle Button**:
  - Heart icon that fills when favorited
  - Instant state update with visual feedback
  - Adds/removes from local database
  - Shows confirmation snackbar

### 3. Favorites Screen
- Displays only favorited products from local database
- **Real-time Updates**: Automatically refreshes when favorites change
- **Search Bar**: Filter favorites by title, description, or brand
- **Category Filters**: Dynamic categories from favorited products only
- **Empty State**: Friendly message when no favorites exist
- **Remove Favorites**: Tap heart icon to remove from favorites

## Architecture

### Offline-First Approach
1. **Initial Load**: Fetches data from API and caches in SQLite database
2. **Subsequent Loads**: Uses cached data while fetching updates
3. **Offline Mode**: Loads from database when network unavailable
4. **Favorites**: Stored locally, persists across app restarts

### Technology Stack
- **Frontend**: Flutter/Dart
- **State Management**: Provider pattern
- **Local Database**: SQLite (sqflite package)
- **HTTP Client**: http package
- **Image Caching**: cached_network_image
- **API**: DummyJSON Products API (https://dummyjson.com/products)

### Project Structure
```
lib/
├── main.dart                    # App entry point with navigation
├── models/
│   └── product.dart            # Product data model
├── database/
│   └── database_helper.dart    # SQLite operations
├── services/
│   └── api_service.dart        # API calls
├── repository/
│   └── product_repository.dart # Data layer (API + DB)
├── providers/
│   └── product_provider.dart   # State management
└── screens/
    ├── list_screen.dart        # Home/Products screen
    ├── detail_screen.dart      # Product details screen
    └── favorites_screen.dart   # Favorites screen
```

## Setup Instructions

### Prerequisites
- Flutter SDK (3.9.2 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Android Emulator or physical device (for mobile)
- **Windows Developer Mode enabled** (required for Android/Windows builds)

### Installation

1. Clone or download the project

2. Navigate to project directory:
   ```bash
   cd pe_prm_se184533
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. **Enable Windows Developer Mode (One-time setup for Android/Windows):**
   - Option A: Run in PowerShell as Administrator:
     ```powershell
     reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" /t REG_DWORD /f /v "AllowDevelopmentWithoutDevLicense" /d "1"
     ```
   - Option B: Manual - Settings → Privacy & Security → For Developers → Toggle "Developer Mode" ON

5. Run the app:
   ```bash
   # For web (works without Developer Mode)
   flutter run -d chrome

   # For Android emulator (requires Developer Mode)
   flutter run -d emulator-5554

   # For Windows desktop (requires Developer Mode)
   flutter run -d windows
   ```

## API Information
- **API Provider**: DummyJSON
- **Endpoint**: https://dummyjson.com/products
- **Data**: 100 products with images, descriptions, categories, prices, ratings
- **Categories**: beauty, fragrances, furniture, groceries, and more

## Key Features Implementation

### Search Functionality
- Real-time filtering as user types
- Searches across title, description, and brand fields
- Case-insensitive matching
- Works on both List and Favorites screens

### Category Filtering
- Automatically extracts unique categories from products
- Dynamic chip generation (no manual input required)
- "All" option to clear filter
- Combines with search for refined results
- Favorites screen shows only categories from favorited items

### Database Tables

**Products Table**:
- Stores all fetched products
- Fields: id, title, description, price, discountPercentage, rating, stock, brand, category, thumbnail, images

**Favorites Table**:
- Stores product IDs of favorited items
- Foreign key relationship with products table
- Unique constraint prevents duplicates

## Testing

### Test Cases
1. **Initial Load**: Verify products load from API
2. **Offline Mode**: Turn off internet, restart app - should load cached data
3. **Search**: Type in search bar - list filters immediately
4. **Category Filter**: Select category - shows only matching products
5. **Add Favorite**: Tap heart on list/detail screen - appears in favorites
6. **Remove Favorite**: Tap heart again - removes from favorites
7. **Navigation**: Tap product - opens detail screen with full info
8. **Empty Favorites**: Check favorites screen before adding any
9. **Error Handling**: Turn off internet on first load - shows error message
10. **Pull to Refresh**: Swipe down on list - refreshes data

## Future Enhancements
- Sort options (price, rating, name)
- Product comparison feature
- Shopping cart functionality
- User reviews and ratings
- Share products
- Dark mode support

## Author
**Duong Minh Hoang**
**Student ID**: SE184533

## License
This project is for educational purposes.
