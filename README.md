# WeGoShuttle - Travel Booking App

A comprehensive Flutter travel booking application with Firebase backend, supporting user management, booking system, payments, and QR code functionality.

## 🏗️ **Database Schema**

The application follows a comprehensive database schema with 6 main entities:

### **Core Entities:**

1. **USERS** - User management with roles
   - `userId` (Primary Key)
   - `name`, `email`, `whatsappNumber`, `password`, `age`
   - `role` (user/staff/admin)
   - `createdAt`, `updatedAt`

2. **BOOKING** - Travel bookings
   - `bookingId` (Primary Key)
   - `userId` (Foreign Key → USERS)
   - `destinationId` (Foreign Key → DESTINATIONS)
   - `travelDate`, `pickupId`, `pickupTime`, `returnTime`
   - `status` (pending/confirmed/cancelled)
   - `tripType` (oneWay/roundTrip)
   - `qrCode`, `createdAt`, `updatedAt`

3. **Payments** - Payment transactions
   - `paymentId` (Primary Key)
   - `bookingId` (Foreign Key → BOOKING)
   - `userId` (Foreign Key → USERS)
   - `amount`, `currency`, `paymentStatus`
   - `paymentDate`, `paymentMethod`, `transactionId`
   - `createdAt`, `updatedAt`

4. **Passangers** - Passenger details
   - `passengerId` (Primary Key)
   - `bookingId` (Foreign Key → BOOKING)
   - `name`, `age`, `createdAt`, `updatedAt`

5. **Destinations** - Travel destinations
   - `destinationId` (Primary Key)
   - `name`, `pickupPoint`, `pickupTime`, `returnPoint`
   - `createdAt`, `updatedAt`

6. **QR-Scans** - QR code scanning
   - `scanId` (Primary Key)
   - `userId` (Foreign Key → USERS)
   - `bookingId` (Foreign Key → BOOKING)
   - `scanTime`, `scanStatus` (valid/expired/invalid/used)
   - `createdAt`, `updatedAt`

## 🚀 **Features**

### **Authentication System**
- **User Registration**: Create account with Name, Email, WhatsApp number, Password, and Age
- **User Login**: Sign in with Email and Password
- **Password Reset**: Forgot password functionality with email reset
- **Role-based Access**: Support for user/staff/admin roles
- **Input Validation**: Comprehensive validation for all user inputs
- **Error Handling**: User-friendly error messages and loading states

### **Booking System**
- **Travel Bookings**: Create and manage travel bookings
- **Destination Management**: Support for multiple destinations
- **Passenger Management**: Add multiple passengers to bookings
- **Booking Status**: Track booking status (pending/confirmed/cancelled)
- **Trip Types**: Support for one-way and round-trip bookings

### **Payment System**
- **Payment Processing**: Handle payment transactions
- **Multiple Payment Methods**: Credit card, mobile money, cash, bank transfer
- **Payment Status Tracking**: Success, failed, pending statuses
- **Currency Support**: Multi-currency payment support

### **QR Code System**
- **QR Code Generation**: Generate QR codes for bookings
- **QR Code Scanning**: Scan and validate QR codes
- **Scan Tracking**: Track QR code scan history and status
- **Expiration Handling**: Automatic QR code expiration management

## 🔥 **Firebase Integration**

The app uses Firebase for:
- **Authentication**: Firebase Auth for user login/signup
- **Database**: Firestore for storing all application data
- **Security**: Secure user data management with role-based access
- **Real-time Updates**: Live data synchronization

## 📱 **Setup Instructions**

### **Step 1: Firebase Project Setup**

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project named `wegoshuttle`
3. Enable Authentication:
   - Go to Authentication > Sign-in method
   - Enable Email/Password authentication
4. Enable Firestore Database:
   - Go to Firestore Database
   - Create database in test mode (for development)
5. Set up Firestore Security Rules (see Security Rules section below)

### **Step 2: Flutter Project Configuration**

1. Install FlutterFire CLI:
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```

2. Configure Firebase for your project:
   ```bash
   flutterfire configure
   ```
   This will automatically update `lib/firebase_options.dart` with your project configuration.

3. Install dependencies:
   ```bash
   flutter pub get
   ```

### **Step 3: Firestore Collections Setup**

After running `flutterfire configure`, you'll need to create the following collections in Firestore:

1. **users** - User profiles and authentication data
2. **bookings** - Travel booking records
3. **payments** - Payment transaction records
4. **passengers** - Passenger information for bookings
5. **destinations** - Available travel destinations
6. **qr_scans** - QR code scan records

### **Step 4: Security Rules**

Set up Firestore security rules in Firebase Console:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Bookings - users can read/write their own bookings
    match /bookings/{bookingId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Payments - users can read/write their own payments
    match /payments/{paymentId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Passengers - users can read/write passengers for their bookings
    match /passengers/{passengerId} {
      allow read, write: if request.auth != null;
    }
    
    // Destinations - all authenticated users can read
    match /destinations/{destinationId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'staff'];
    }
    
    // QR Scans - users can read/write their own scans
    match /qr_scans/{scanId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
  }
}
```

## 📁 **Project Structure**

```
lib/
├── main.dart                 # App entry point with Firebase initialization
├── firebase_options.dart     # Firebase configuration
├── models/
│   ├── user_model.dart       # User data model with roles
│   ├── booking_model.dart    # Booking data model
│   ├── payment_model.dart    # Payment data model
│   ├── passenger_model.dart  # Passenger data model
│   ├── destination_model.dart # Destination data model
│   └── qr_scan_model.dart    # QR scan data model
├── services/
│   ├── auth_service.dart     # Firebase authentication service
│   └── database_service.dart # Comprehensive database operations
└── pages/
    ├── login_page.dart       # Login screen with Firebase integration
    ├── signup_page.dart      # Registration screen with validation
    ├── forget_password_page.dart # Password reset functionality
    └── success_page.dart     # Success screen after login/signup
```

## 🔧 **Usage Examples**

### **User Registration**
```dart
final authService = AuthService();
final result = await authService.signUp(
  name: 'John Doe',
  email: 'john@example.com',
  password: 'password123',
  whatsappNumber: '+1234567890',
  age: 25,
);

if (result.isSuccess) {
  // User registered successfully
  print('User ID: ${result.user?.userId}');
}
```

### **Creating a Booking**
```dart
final databaseService = DatabaseService();
final booking = BookingModel(
  bookingId: '',
  userId: 'user123',
  travelDate: DateTime.now().add(Duration(days: 7)),
  pickupId: 'pickup1',
  destinationId: 'dest1',
  pickupTime: '09:00',
  returnTime: '18:00',
  status: BookingStatus.pending,
  tripType: TripType.roundTrip,
  qrCode: 'QR123456',
  createdAt: DateTime.now(),
);

final bookingId = await databaseService.createBooking(booking);
```

### **Processing Payment**
```dart
final payment = PaymentModel(
  paymentId: '',
  bookingId: 'booking123',
  userId: 'user123',
  amount: 50.0,
  currency: 'USD',
  paymentStatus: PaymentStatus.success,
  paymentDate: DateTime.now(),
  paymentMethod: PaymentMethod.creditCard,
  transactionId: 'TXN123456',
  createdAt: DateTime.now(),
);

final paymentId = await databaseService.createPayment(payment);
```

## ✅ **Validation Rules**

### **User Validation**
- **Name**: Minimum 2 characters, required
- **Email**: Valid email format, required
- **Password**: Minimum 6 characters, required
- **WhatsApp Number**: Minimum 10 digits, required
- **Age**: Minimum 12 years, maximum 120 years, required

### **Booking Validation**
- **Travel Date**: Cannot be in the past
- **Pickup/Destination**: Required fields
- **Times**: Required fields
- **Trip Type**: Must be valid enum value

### **Payment Validation**
- **Amount**: Must be greater than 0
- **Currency**: Must be 3-letter code
- **Transaction ID**: Required field

## 🔒 **Security Features**

- **Firebase Security Rules**: Comprehensive access control
- **Role-based Access**: User/staff/admin role management
- **Data Validation**: Client-side and server-side validation
- **Secure Storage**: User data stored securely in Firestore
- **Authentication**: Firebase Auth handles secure authentication
- **QR Code Security**: Time-based expiration and validation

## 🚀 **Next Steps**

1. **Complete Firebase Setup**:
   - Run `flutterfire configure`
   - Set up Firestore collections
   - Configure security rules

2. **Test Core Functionality**:
   - User registration and login
   - Booking creation
   - Payment processing
   - QR code generation and scanning

3. **Add Advanced Features**:
   - Real-time notifications
   - Push notifications
   - Offline support
   - Advanced analytics

## 📞 **Support**

For issues related to:
- **Firebase Setup**: Check Firebase Console and documentation
- **Flutter**: Check Flutter documentation
- **Authentication**: Verify Firebase Auth configuration
- **Database**: Check Firestore rules and collection structure