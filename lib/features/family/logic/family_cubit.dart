import 'package:darna_app/core/constants/load_status.dart';
import 'package:darna_app/features/auth/data/auth_repository.dart';
import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/family/logic/family_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Loads the household and handles invitations, joining and profile changes.
///
/// The profile is one member of the household, so it is edited here too:
/// a separate copy would go out of sync with the member list.
///
/// [inviteMember], [joinHousehold] and [updateProfile] throw
/// `AppException` when they fail (e.g. offline); the screens show the
/// translated message and nothing is changed.
class FamilyCubit extends Cubit<FamilyState> {
  FamilyCubit(this._family, this._auth) : super(FamilyState());

  final FamilyRepository _family;
  final AuthRepository _auth;

  /// Loads (or reloads, e.g. after sign-in) the household and current member.
  /// With an online account it first fetches the latest members; offline,
  /// the copy saved on the phone is shown.
  Future<void> load() async {
    if (!state.status.isLoaded) emit(state.copyWith(status: LoadStatus.loading));
    try {
      await _family.sync();
    } catch (e) {
      // Offline or backend error: keep going with the phone's copy.
      debugPrint('FamilyCubit.sync: $e');
    }
    try {
      await _refresh();
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.failure, error: '$e'));
    }
  }

  Future<Member> inviteMember({
    required String name,
    required String email,
    MemberRole role = MemberRole.member,
  }) async {
    final member = await _family.inviteMember(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      role: role,
    );
    await _refresh();
    return member;
  }

  /// Joins another household with an invite code; returns its name.
  Future<String> joinHousehold(String code) async {
    await _family.joinHousehold(code.trim().toUpperCase());
    await _refresh();
    return state.householdName;
  }

  /// Saves the signed-in member's own details.
  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    await _family.updateMember(state.me.copyWith(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
    ));
    await _refresh();
  }

  Future<void> _refresh() async {
    final name = await _family.fetchHouseholdName();
    final members = await _family.fetchMembers();
    final meId = await _auth.currentMemberId();
    emit(FamilyState(
      status: LoadStatus.loaded,
      householdName: name,
      members: members,
      meId: meId,
    ));
  }
}
