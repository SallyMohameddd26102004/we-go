import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { user, staff, admin }

class UserModel {
  final String userId;
  final String name;
  final String email;
  final String whatsappNumber;
  final String password; // This will be hashed by Firebase Auth
  final int age;
  final UserRole role;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.whatsappNumber,
    required this.password,
    required this.age,
    required this.role,
    required this.createdAt,
    this.updatedAt,
  });

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'whatsappNumber': whatsappNumber,
      'password': password,
      'age': age,
      'role': role.name,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Create UserModel from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      whatsappNumber: map['whatsappNumber'] ?? '',
      password: map['password'] ?? '',
      age: map['age'] ?? 0,
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.user,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // Validation methods
  static String? validateName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'Name is required';
    }
    if (name.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? validateEmail(String? email) {
    if (email == null || email.trim().isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email.trim())) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? validateWhatsAppNumber(String? whatsappNumber) {
    if (whatsappNumber == null || whatsappNumber.trim().isEmpty) {
      return 'WhatsApp number is required';
    }
    
    // Remove all non-digit characters for validation
    final cleanNumber = whatsappNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanNumber.length < 10) {
      return 'WhatsApp number must be at least 10 digits';
    }
    
    return null;
  }

  static String? validateAge(String? ageString) {
    if (ageString == null || ageString.trim().isEmpty) {
      return 'Age is required';
    }
    
    final age = int.tryParse(ageString.trim());
    if (age == null) {
      return 'Please enter a valid age';
    }
    
    if (age < 12) {
      return 'Age must be at least 12 years';
    }
    
    if (age > 120) {
      return 'Please enter a valid age';
    }
    
    return null;
  }

  // Validate all fields at once
  static Map<String, String?> validateAll({
    required String? name,
    required String? email,
    required String? password,
    required String? whatsappNumber,
    required String? age,
  }) {
    return {
      'name': validateName(name),
      'email': validateEmail(email),
      'password': validatePassword(password),
      'whatsappNumber': validateWhatsAppNumber(whatsappNumber),
      'age': validateAge(age),
    };
  }

  // Check if all validations pass
  static bool isValid(Map<String, String?> validations) {
    return validations.values.every((error) => error == null);
  }
}
