import 'package:darna_app/core/database/db_codec.dart';
import 'package:equatable/equatable.dart';

enum MemberRole { owner, admin, member }

class Member extends Equatable {
  const Member({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatarAsset,
    this.phone = '',
    this.isPending = false,
    this.inviteCode,
    this.remoteUserId,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final MemberRole role;
  final String avatarAsset;
  final bool isPending;
  final String? inviteCode;

  /// The online account (Supabase user id) this member is linked to; null
  /// for demo members and pending invitations.
  final String? remoteUserId;

  Member copyWith({
    String? name,
    String? email,
    String? phone,
    MemberRole? role,
    bool? isPending,
    String? remoteUserId,
  }) =>
      Member(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        role: role ?? this.role,
        avatarAsset: avatarAsset,
        isPending: isPending ?? this.isPending,
        inviteCode: inviteCode,
        remoteUserId: remoteUserId ?? this.remoteUserId,
      );

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get roleLabel => switch (role) {
        MemberRole.owner => 'Household owner',
        MemberRole.admin => 'Admin',
        MemberRole.member => 'Member',
      };

  /// A row of the `members` table.
  Map<String, Object?> toMap({required String householdId}) => {
        'id': id,
        'household_id': householdId,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name,
        'avatar_asset': avatarAsset,
        'is_pending': dbBool(isPending),
        'invite_code': inviteCode,
        'remote_user_id': remoteUserId,
      };

  factory Member.fromMap(Map<String, Object?> row) => Member(
        id: row['id'] as String,
        name: row['name'] as String,
        email: row['email'] as String,
        phone: row['phone'] as String? ?? '',
        role: MemberRole.values.byName(row['role'] as String),
        avatarAsset: row['avatar_asset'] as String,
        isPending: parseDbBool(row['is_pending']),
        inviteCode: row['invite_code'] as String?,
        remoteUserId: row['remote_user_id'] as String?,
      );

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        role,
        avatarAsset,
        isPending,
        inviteCode,
        remoteUserId,
      ];
}
