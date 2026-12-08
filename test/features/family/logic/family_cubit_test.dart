import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/auth/data/in_memory_auth_repository.dart';
import 'package:darna_app/features/family/data/in_memory_family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/family/logic/family_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryAuthRepository auth;
  late FamilyCubit cubit;

  setUp(() async {
    final family = InMemoryFamilyRepository(
      householdName: SeedData.householdName,
      members: SeedData.members(),
    );
    auth = InMemoryAuthRepository(family);
    cubit = FamilyCubit(family, auth);
    await cubit.load();
  });

  tearDown(() => cubit.close());

  test('seeded household; me is the owner before sign-in', () {
    final s = cubit.state;
    expect(s.householdName, 'Larbi household');
    expect(s.members.map((m) => m.name),
        ['Maya Larbi', 'Omar Larbi', 'Lina Larbi']);
    expect(s.me.id, 'm1');
    expect(s.memberById('m2').name, 'Omar Larbi');
  });

  test('hasMemberWithEmail ignores case', () {
    expect(cubit.state.hasMemberWithEmail('OMAR.larbi@example.com'), isTrue);
    expect(cubit.state.hasMemberWithEmail('nobody@example.com'), isFalse);
  });

  test('inviteMember adds a pending member with a code, listed last',
      () async {
    final m = await cubit.inviteMember(
      name: ' Samira Larbi ',
      email: 'Samira@Example.com',
      role: MemberRole.admin,
    );

    expect(m.name, 'Samira Larbi');
    expect(m.email, 'samira@example.com');
    expect(m.role, MemberRole.admin);
    expect(m.isPending, isTrue);
    expect(m.inviteCode, matches(RegExp(r'^DARNA-[A-Z0-9]{4}$')));
    expect(cubit.state.members.last.id, m.id);
    expect(cubit.state.activeMembers.length, 3);
    expect(cubit.state.pendingInviteCount, 1);
  });

  test('load after sign-in makes that member "me"', () async {
    await auth.signIn(login: 'omar.larbi@example.com', password: 'x');
    await cubit.load();
    expect(cubit.state.me.id, 'm2');
  });

  test('updateProfile changes my member', () async {
    await auth.signIn(login: 'maya.larbi@example.com', password: 'x');
    await cubit.load();
    await cubit.updateProfile(
      name: ' Mayssa Larbi ',
      email: 'Mayssa@example.com',
      phone: '+213 661 22 33 44',
    );

    final me = cubit.state.me;
    expect(me.id, 'm1');
    expect(me.name, 'Mayssa Larbi');
    expect(me.email, 'mayssa@example.com');
    expect(me.phone, '+213 661 22 33 44');
  });
}
