# DIZZZY Inventory & Stock Management System (Flutter Mobile App)

**[Download Android APK (v1.0.0)](https://github.com/Dannytech04/inventory-stock-manager/releases/latest)**

An offline-first Flutter inventory and stock-control application powered by transactional **SQLite** tables (`products` + `stock_movements`) for tracking hardware, spare parts, barcodes/serials, profit margins, and low-stock alerts.

## Key Features
- **Transactional SQLite Stock Ledger:** Updates stock quantities and logs `IN` / `OUT` audit entries atomically inside database transactions with foreign-key cascade rules.
- **Barcode, Serial & SKU Lookup:** Tracks UPC/EAN barcodes, laptop serial numbers, and IMEIs alongside SKUs, suppliers, and categories.
- **Real-Time Valuation & Low-Stock Alerts:** Calculates total units in stock, invested cost value, projected retail valuation, and profit margins while flagging items at or below reorder thresholds.
- **Material 3 Light & Dark Themes:** Includes an instant `₦` / `$` currency toggle and persistent theme preferences.

## Tech Stack
- **Framework:** Flutter & Dart (Material 3)
- **Local Persistence:** `sqflite` (transactional SQLite) & `shared_preferences`
- **Testing:** `flutter_test` & `sqflite_common_ffi` unit and widget tests