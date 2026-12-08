enum MemberRole { owner, admin, member }

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatarAsset,
    this.phone = '',
    this.isPending = false,
    this.inviteCode,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final MemberRole role;
  final String avatarAsset;
  final bool isPending;
  final String? inviteCode;

  Member copyWith({String? name, String? email, String? phone}) => Member(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        role: role,
        avatarAsset: avatarAsset,
        isPending: isPending,
        inviteCode: inviteCode,
      );

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get roleLabel => switch (role) {
        MemberRole.owner => 'Household owner',
        MemberRole.admin => 'Admin',
        MemberRole.member => 'Member',
      };
}
