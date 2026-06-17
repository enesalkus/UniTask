import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final List<String> skills;
  final double trustScore;
  final bool isVerified;
  final double walletBalance;
  final bool isAdmin;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.skills = const [],
    this.trustScore = 0.0,
    this.isVerified = false,
    this.walletBalance = 0.0,
    this.isAdmin = false,
  });

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    List<String>? skills,
    double? trustScore,
    bool? isVerified,
    double? walletBalance,
    bool? isAdmin,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      skills: skills ?? this.skills,
      trustScore: trustScore ?? this.trustScore,
      isVerified: isVerified ?? this.isVerified,
      walletBalance: walletBalance ?? this.walletBalance,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    skills,
    trustScore,
    isVerified,
    walletBalance,
    isAdmin,
  ];
}
