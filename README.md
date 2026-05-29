# The Style Hub — Flutter Fashion Store App

A premium fashion e-commerce mobile application built with Flutter and Firebase (Phase 1: Frontend only).

---

## 📁 Project Structure

lib/
├── main.dart
├── models/
│   ├── product.dart
│   ├── cart_item.dart
│   └── order.dart
├── providers/
│   ├── auth_provider.dart
│   ├── cart_provider.dart
│   ├── wishlist_provider.dart
│   └── order_provider.dart
├── screens/
│   ├── splash_screen.dart
│   ├── main_navigation.dart
│   ├── search_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── product/
│   │   ├── product_listing_screen.dart
│   │   └── product_details_screen.dart
│   ├── cart/
│   │   └── cart_screen.dart
│   ├── checkout/
│   │   ├── checkout_screen.dart
│   │   ├── checkout_payment_screen.dart
│   │   └── checkout_review_screen.dart
│   ├── wishlist/
│   │   └── wishlist_screen.dart
│   └── profile/
│       ├── profile_screen.dart
│       ├── edit_profile_screen.dart
│       ├── change_password_screen.dart
│       ├── orders_screen.dart
│       ├── settings_screen.dart
│       └── help_screen.dart
├── services/
│   └── dummy_data_service.dart
├── widgets/
│   └── shared_widgets.dart
└── utils/
├── app_theme.dart
└── page_transitions.dart

---

## 🛍 Product Catalogue

The app ships with **12 dummy products** across **6 categories**.

| ID | Name | Brand | Category | Price |
|----|------|-------|----------|-------|
| p001 | Silk Drape Blouse | ÉLITE | Tops | $89.99 |
| p002 | Linen Wrap Top | TERRA | Tops | $64.99 |
| p003 | Midnight Velvet Dress | NOIR | Dresses | $189.99 |
| p004 | Floral Maxi Dress | BLOOM | Dresses | $114.99 |
| p005 | Slim Oxford Shirt | CREST | Men | $79.99 |
| p006 | Tailored Chino Pants | CREST | Men | $94.99 |
| p007 | Gold Chain Necklace | AURUM | Accessories | $44.99 |
| p008 | Structured Tote Bag | CRAFT | Accessories | $224.99 |
| p009 | Cashmere Blend Coat | ÉLITE | Outerwear | $349.99 |
| p010 | Oversized Denim Jacket | INDIGO | Outerwear | $119.99 |
| p011 | Leather Block Heels | STRIDE | Footwear | $159.99 |
| p012 | Minimalist Sneakers | STRIDE | Footwear | $129.99 |

---

## 🖼 Adding Product Images

All product images are loaded from the `assets/images/` folder.

### Step 1 — Add your images

Place your product images inside:

assets/images/

Name them exactly as follows:

product1.jpg   → Silk Drape Blouse
product2.jpg   → Linen Wrap Top
product3.jpg   → Midnight Velvet Dress
product4.jpg   → Floral Maxi Dress
product5.jpg   → Slim Oxford Shirt
product6.jpg   → Tailored Chino Pants
product7.jpg   → Gold Chain Necklace
product8.jpg   → Structured Tote Bag
product9.jpg   → Cashmere Blend Coat
product10.jpg  → Oversized Denim Jacket
product11.jpg  → Leather Block Heels
product12.jpg  → Minimalist Sneakers

### Step 2 — Declare assets in pubspec.yaml

Make sure your `pubspec.yaml` includes:

```yaml
flutter:
  assets:
    - assets/images/
```

### Step 3 — Supported formats

.jpg  .jpeg  .png  .webp

Recommended size: **800 × 1000 px** (portrait, 4:5 ratio).

---

## 🎨 Design System

| Token | Value | Usage |
|-------|-------|-------|
| Primary | `#0F766E` | AppBar, active states, borders |
| Accent | `#C9A44C` | Buttons, active nav icons, highlights |
| Background | `#F3F4F6` | Page backgrounds |
| Surface | `#FFFFFF` | Cards, sheets, inputs |
| Text Dark | `#1F2937` | Headings, body text |
| Text Medium | `#6B7280` | Subtitles, labels |
| Text Light | `#9CA3AF` | Placeholders, inactive |
| Error | `#EF4444` | Errors, sale badges |
| Success | `#10B981` | Order delivered, free shipping |

**Fonts**
- Headings → `Cormorant Garamond` (serif, luxury feel)
- Body / UI → `Jost` (clean sans-serif)

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1
  google_fonts: ^6.1.0
  cached_network_image: ^3.3.0
  smooth_page_indicator: ^1.1.0
  flutter_staggered_animations: ^1.1.1
  badges: ^3.1.2
  shimmer: ^3.0.0
  cupertino_icons: ^1.0.6
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- Android Studio / VS Code
- Android emulator or physical device

### Installation

```bash
# 1. Clone the repository
cd style-hub

# 2. Install dependencies
flutter pub get

# 3. Add product images to assets/images/

# 4. Run the app
flutter run
```

---

## 📱 Screens

| Screen | Description |
|--------|-------------|
| Splash | Animated logo with brand reveal |
| Login | Email/password sign in with forgot password |
| Register | Full account creation with password strength |
| Home | Banner carousel, categories, featured products |
| Product Listing | Grid/list view with sort and filter |
| Product Details | Images, size/color picker, add to cart |
| Cart | Item management, quantity, order summary |
| Checkout — Delivery | Address form, delivery method selection |
| Checkout — Payment | Card input with live preview, PayPal, COD |
| Checkout — Review | Full order summary before placing |
| Order Placed | Confirmation dialog with order ID |
| Wishlist | Saved products, add all to cart |
| Search | Live search with recent and trending |
| Profile | User info, stats, menu navigation |
| Edit Profile | Update name, email, phone, address |
| Change Password | Current + new password with validation |
| My Orders | Dynamic order history with status tabs |
| Settings | Notifications, appearance, security toggles |
| Help & Support | FAQ accordion, contact options, ticket form |

---

## 🗂 State Management

The app uses **Provider** for all state:

| Provider | Responsibility |
|----------|----------------|
| `AuthProvider` | User data, login/register/logout, orders count |
| `CartProvider` | Cart items, add/remove/update quantity, totals |
| `WishlistProvider` | Wishlist items, toggle, clear |
| `OrderProvider` | Placed orders, dynamic order history |

---

## 🔄 Key User Flows

Register → Home → Browse Products → Product Details
→ Add to Cart → Cart → Checkout (Delivery)
→ Checkout (Payment) → Checkout (Review)
→ Place Order → Order saved to OrderProvider
→ My Orders shows real order

Browse → Wishlist → Add All to Cart → Wishlist cleared

Profile → Saved Addresses → Add New Address → Saved instantly

---

## 📋 Phase 2 — Firebase Integration (Upcoming)

- Firebase Authentication (email/password, Google Sign-In)
- Cloud Firestore (products, orders, user profiles)
- Firebase Storage (product images)
- Real-time order status updates
- Admin panel (product management)

---

## 👩‍💻 Author

**Faculty of Computing and IT**
Bachelor of Science in Applied Information Technology
Module: CIT211 — Mobile Software Development

---

## 📄 License

This project is for academic use only.