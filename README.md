# 🛒 Gree Mart – Grocery Shopping App

A grocery shopping mobile application built using **Flutter, Dart, and Firebase**. Gree Mart allows customers to browse grocery products, manage their shopping cart, place orders, and track order status. It also includes an admin dashboard for managing customer orders.

## 📱 Project Overview

Gree Mart is designed to provide a simple and convenient online grocery shopping experience.

### ✨ Features

**Customer Features**
- User registration and login using Firebase Authentication.
- Browse grocery products from Cloud Firestore.
- Add products to cart.
- Increase or decrease product quantities.
- Persistent shopping cart.
- Checkout with customer details.
- Cash on Delivery (COD).
- Demo UPI payment option (not a real payment gateway).
- Unique order ID generation.
- Order success screen.
- View previous orders.
- Track order status in real time.

**Admin Features**
- Separate admin login.
- View customer orders.
- View customer and order details.
- Update order status.
- Update payment status.

### 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Database |
| VS Code | Development environment |
| Git & GitHub | Version control |

## 📸 Application Screenshots

Add your actual application screenshots in the `screenshots` folder.

| Screen | Screenshot |
|---|---|
| Home / Products | `screenshots/home.png` |
| Shopping Cart | `screenshots/cart.png` |
| Checkout | `screenshots/checkout.png` |
| Order Success | `screenshots/order-success.png` |
| My Orders | `screenshots/my-orders.png` |
| Admin Dashboard | `screenshots/admin-dashboard.png` |

## 🚀 Getting Started

### Prerequisites

Install the following:
- Flutter SDK
- Dart SDK (included with Flutter)
- Android Studio or VS Code
- Android device or emulator
- Firebase account

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/Greeshma-3/gree-mart-flutter.git
```

**2. Open the project**

```bash
cd gree-mart-flutter
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Configure Firebase**

Connect the project to your own Firebase project using FlutterFire CLI.

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Enable Email/Password authentication in Firebase Authentication.

Create a Cloud Firestore database and configure the required collections and security rules.

The Android Firebase configuration file should be placed at:

```text
android/app/google-services.json
```

The generated Flutter configuration should be available at:

```text
lib/firebase_options.dart
```

**5. Run the application**

```bash
flutter run
```

## 🔥 Firebase Database Structure

The application uses Cloud Firestore.

```text
Firestore
│
├── products
│   ├── productId
│   └── product details
│
├── users
│   └── userId
│       ├── role
│       └── cart
│           └── productId
│
└── orders
    └── orderId
        ├── userId
        ├── customer details
        ├── items
        ├── total
        ├── payment method
        └── order status
```

### Order Status

- Placed
- Processing
- Delivered

## 📦 APK Download

The Android release APK is available for testing.

**APK filename:** `app-release.apk`

Generated using:

```bash
flutter build apk --release
```

Output location:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Upload the APK to the GitHub Releases section or your assignment submission portal.

## 🔐 Security Notes

- Firebase Authentication is used for customer login.
- Firestore security rules restrict access to customer-specific data.
- Admin privileges are controlled through user roles.
- Never upload Firebase Admin SDK service-account private keys or passwords.
- The UPI option is a demonstration only and does not process real payments.

## 👨‍💻 Developer

**Greeshma-3**

GitHub: https://github.com/Greeshma-3

## 📄 License

This project was developed as an academic / demonstration project.

## Application Screenshots

### Login
![Login](screenshots/01-login.png)

### Registration
![Register](screenshots/02-register.png)

### Home
![Home](screenshots/04-home-products.png)

### Shopping Cart
![Cart](screenshots/05-shopping-cart.png)

### Checkout
![Checkout](screenshots/06-checkout.png)

### Order Success
![Success](screenshots/07-order-success.png)

### My Orders
![Orders](screenshots/08-my-orders.png)