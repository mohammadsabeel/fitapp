import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String email;
  final String name;
  final String role; // 'trainee', 'trainer', 'admin'
  final String profilePictureUrl;
  final bool isActive;
  final DateTime createdAt;
  final Map<String, dynamic> additionalData;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    required this.profilePictureUrl,
    required this.isActive,
    required this.createdAt,
    required this.additionalData,
  });

  // Factory constructor to create UserModel from Firestore document
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      role: data['role'] ?? 'trainee',
      profilePictureUrl: data['profilePictureUrl'] ?? '',
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      additionalData: data['additionalData'] ?? {},
    );
  }

  // Convert UserModel to Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'role': role,
      'profilePictureUrl': profilePictureUrl,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'additionalData': additionalData,
    };
  }

  // Copy with method for updating user data
  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? role,
    String? profilePictureUrl,
    bool? isActive,
    DateTime? createdAt,
    Map<String, dynamic>? additionalData,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      additionalData: additionalData ?? this.additionalData,
    );
  }

  // Check if user is a trainee
  bool get isTrainee => role == 'trainee';

  // Check if user is a trainer
  bool get isTrainer => role == 'trainer';

  // Check if user is an admin
  bool get isAdmin => role == 'admin';

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, name: $name, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel &&
        other.id == id &&
        other.email == email &&
        other.name == name &&
        other.role == role;
  }

  @override
  int get hashCode {
    return id.hashCode ^ email.hashCode ^ name.hashCode ^ role.hashCode;
  }
}

// Additional data models for specific roles

// Trainee specific data
class TraineeData {
  final double? height;
  final double? weight;
  final String? fitnessGoal;
  final String? experienceLevel;
  final List<String> preferredWorkoutTypes;
  final String? assignedTrainerId;
  final Map<String, dynamic> healthConditions;

  TraineeData({
    this.height,
    this.weight,
    this.fitnessGoal,
    this.experienceLevel,
    this.preferredWorkoutTypes = const [],
    this.assignedTrainerId,
    this.healthConditions = const {},
  });

  factory TraineeData.fromMap(Map<String, dynamic> map) {
    return TraineeData(
      height: map['height']?.toDouble(),
      weight: map['weight']?.toDouble(),
      fitnessGoal: map['fitnessGoal'],
      experienceLevel: map['experienceLevel'],
      preferredWorkoutTypes: List<String>.from(
        map['preferredWorkoutTypes'] ?? [],
      ),
      assignedTrainerId: map['assignedTrainerId'],
      healthConditions: Map<String, dynamic>.from(
        map['healthConditions'] ?? {},
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'height': height,
      'weight': weight,
      'fitnessGoal': fitnessGoal,
      'experienceLevel': experienceLevel,
      'preferredWorkoutTypes': preferredWorkoutTypes,
      'assignedTrainerId': assignedTrainerId,
      'healthConditions': healthConditions,
    };
  }
}

// Trainer specific data
class TrainerData {
  final String? bio;
  final List<String> certifications;
  final List<String> specializations;
  final int? experienceYears;
  final List<String> assignedTraineeIds;
  final bool isVerified;
  final Map<String, dynamic> qualifications;

  TrainerData({
    this.bio,
    this.certifications = const [],
    this.specializations = const [],
    this.experienceYears,
    this.assignedTraineeIds = const [],
    this.isVerified = false,
    this.qualifications = const {},
  });

  factory TrainerData.fromMap(Map<String, dynamic> map) {
    return TrainerData(
      bio: map['bio'],
      certifications: List<String>.from(map['certifications'] ?? []),
      specializations: List<String>.from(map['specializations'] ?? []),
      experienceYears: map['experienceYears'],
      assignedTraineeIds: List<String>.from(map['assignedTraineeIds'] ?? []),
      isVerified: map['isVerified'] ?? false,
      qualifications: Map<String, dynamic>.from(map['qualifications'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bio': bio,
      'certifications': certifications,
      'specializations': specializations,
      'experienceYears': experienceYears,
      'assignedTraineeIds': assignedTraineeIds,
      'isVerified': isVerified,
      'qualifications': qualifications,
    };
  }
}

// Admin specific data
class AdminData {
  final String? department;
  final List<String> permissions;
  final bool isSuperAdmin;
  final Map<String, dynamic> accessLevels;

  AdminData({
    this.department,
    this.permissions = const [],
    this.isSuperAdmin = false,
    this.accessLevels = const {},
  });

  factory AdminData.fromMap(Map<String, dynamic> map) {
    return AdminData(
      department: map['department'],
      permissions: List<String>.from(map['permissions'] ?? []),
      isSuperAdmin: map['isSuperAdmin'] ?? false,
      accessLevels: Map<String, dynamic>.from(map['accessLevels'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'department': department,
      'permissions': permissions,
      'isSuperAdmin': isSuperAdmin,
      'accessLevels': accessLevels,
    };
  }
}
