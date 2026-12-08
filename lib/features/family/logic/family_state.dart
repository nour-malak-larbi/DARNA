import 'package:darna_app/core/constants/load_status.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:equatable/equatable.dart';

/// The household, its members, and which member is using the app.
class FamilyState extends Equatable {
  FamilyState({
    this.status = LoadStatus.initial,
    this.householdName = '',
    List<Member> members = const [],
    this.meId,
    this.error,
  }) : members = List.unmodifiable([
          ...members.where((m) => !m.isPending),
          ...members.where((m) => m.isPending),
        ]);

  final LoadStatus status;
  final String householdName;

  /// Active members first, then pending invitations.
  final List<Member> members;

  /// The signed-in member; null when nobody is signed in.
  final String? meId;
  final String? error;

  FamilyState copyWith({LoadStatus? status, String? error}) => FamilyState(
        status: status ?? this.status,
        householdName: householdName,
        members: members,
        meId: meId,
        error: error,
      );

  /// The member using the app (the owner until someone signs in).
  Member get me => meId == null ? members.first : memberById(meId!);

  Member memberById(String id) => members.firstWhere((m) => m.id == id);

  /// Members who have joined (not pending invitations).
  List<Member> get activeMembers =>
      members.where((m) => !m.isPending).toList();

  int get pendingInviteCount => members.where((m) => m.isPending).length;

  bool hasMemberWithEmail(String email) {
    final wanted = email.trim().toLowerCase();
    return members.any((m) => m.email.toLowerCase() == wanted);
  }

  @override
  List<Object?> get props => [status, householdName, members, meId, error];
}
