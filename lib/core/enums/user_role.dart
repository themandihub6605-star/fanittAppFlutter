// File: lib/core/enums/user_role.dart
import '../services/purchase_policy.dart';

enum UserRole {
  fan('fan'),
  creator('creator'),
  brand('brand'),
  agency('agency'),
  admin('admin');

  const UserRole(this.value);

  final String value;

  static UserRole fromValue(String? value) =>
      UserRole.values.firstWhere((role) => role.value == value, orElse: () => UserRole.fan);

  /// Roles this mobile app is built for (fans shop in Fanitt Store).
  /// Used by the router to check an account's role — keep all four here.
  static const List<UserRole> appRoles = [UserRole.fan, UserRole.creator, UserRole.brand, UserRole.agency];

  /// Roles a NEW account can pick when signing up. iPhone (first release):
  /// only Creator and Brand — Fan and Agency come back later. Accounts that
  /// already are fans or agencies still sign in as normal.
  static List<UserRole> get signupRoles => PurchasePolicy.showStoreFeatures ? appRoles : const [UserRole.creator, UserRole.brand];

  bool get isAppRole => appRoles.contains(this);

  String get label => switch (this) {
    UserRole.fan => 'Fan',
    UserRole.creator => 'Creator',
    UserRole.brand => 'Brand',
    UserRole.agency => 'Agency',
    UserRole.admin => 'Admin',
  };
}

enum VerificationStatus {
  unverified,
  pending,
  verified,
  rejected;

  static VerificationStatus? fromValue(String? value) {
    if (value == null) return null;
    return VerificationStatus.values.firstWhere(
          (status) => status.name == value,
      orElse: () => VerificationStatus.unverified,
    );
  }

  bool get blocksAccess => this == VerificationStatus.pending || this == VerificationStatus.rejected;

  String get label => switch (this) {
    VerificationStatus.unverified => 'Not verified',
    VerificationStatus.pending => 'Under review',
    VerificationStatus.verified => 'Verified',
    VerificationStatus.rejected => 'Not approved',
  };
}