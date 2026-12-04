# Admin Interface Implementation Plan

This document outlines the steps to build the administration system for the food delivery application (vegetables and fruits).

## User Review Required
> [!IMPORTANT]
> The default admin credentials will be:
> **Name**: `admin`
> **Phone**: `00000000`
> Please review if these credentials are acceptable.
> Also, modifying the database schema (`orders` table) will require incrementing the database version. Existing users might have their data wiped out during development if the DB is uninstalled, or we can handle it via `onUpgrade`. I will implement the DB upgrade gracefully, but be aware.

## Proposed Changes

### Database Layer
#### [MODIFY] [db_helper.dart](file:///c:/Users/lenovo/Desktop/new/food/food_application/lib/database/db_helper.dart)
- Increment database version to 2.
- Add `status TEXT DEFAULT 'قيد الانتظار'` to user `orders` table.
- Implement `onUpgrade` to alter the `orders` table and add the `status` column.
- Add functions: `getAllOrders()`, `updateOrderStatus(orderId, status)`, `updateProduct(productMap)`, `deleteProduct(productId)`, `updateCategory(categoryMap)`, `deleteCategory(categoryId)`.

---

### State Management layer
#### [NEW] [admin_state.dart](file:///c:/Users/lenovo/Desktop/new/food/food_application/lib/state/admin_state.dart)
- Create a `ChangeNotifier` to manage the state of the Admin dashboard.
- It will hold lists of `categories`, `products`, and `orders`.
- Methods: `loadAllData()`, `addProduct()`, `editProduct()`, `deleteProduct()`, `addCategory()`, `changeOrderStatus()`.

---

### UI Layer: Login
#### [MODIFY] [login_screen.dart](file:///c:/Users/lenovo/Desktop/new/food/food_application/lib/screens/login_screen.dart)
- Check if inputs equal `admin` and `00000000`.
- If true, navigate to `AdminMainScreen` instead of `MainScreen`.

---

### UI Layer: Admin Screens
#### [NEW] [admin_main_screen.dart](file:///c:/Users/lenovo/Desktop/new/food/food_application/lib/screens/admin/admin_main_screen.dart)
- A dashboard with tiles/cards for "Manage Categories", "Manage Products", and "Manage Orders".

#### [NEW] [manage_categories_screen.dart](file:///c:/Users/lenovo/Desktop/new/food/food_application/lib/screens/admin/manage_categories_screen.dart)
- List existing categories.
- Functionality to add a new category with a custom icon. (Initial setup will suggest Vegetables and Fruits).

#### [NEW] [manage_products_screen.dart](file:///c:/Users/lenovo/Desktop/new/food/food_application/lib/screens/admin/manage_products_screen.dart)
- List all products.
- Edit existing product prices or names.
- Add a new product (assigning a category from the existing list).

#### [NEW] [manage_orders_screen.dart](file:///c:/Users/lenovo/Desktop/new/food/food_application/lib/screens/admin/manage_orders_screen.dart)
- Display all orders placed by users.
- Display Order details (items, quantity).
- Buttons to change status: "استلام الطلب" (Accept Order) -> "تم التوصيل" (Delivered).

## Verification Plan
### Automated Tests
- Run `flutter analyze` and `flutter test` (if applicable) to ensure code compiles cleanly.
### Manual Verification
1. Open the app and enter `admin` / `00000000` in the Login Screen.
2. Verify that Admin Dashboard opens.
3. Go to Manage Categories and add "الخضروات" and "الفواكه".
4. Go to Manage Products and add a product with a price.
5. Log out, log in as a regular user, add the new product to the cart, and checkout.
6. Log back in as `admin`, go to Manage Orders, see the new order, change its status to "تم التوصيل", and verify the status is updated.
