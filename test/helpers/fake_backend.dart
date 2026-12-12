import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/services/device_token_remote.dart';
import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/auth/data/auth_gateway.dart';
import 'package:darna_app/features/family/data/household_remote.dart';
import 'package:darna_app/features/family/data/models/member.dart';

/// A pretend Supabase project, shared by several "phones" in a test. It
/// applies the same rules as the real backend (owner on create, only
/// owners/admins invite, single-use codes) and can be switched [offline].
class FakeServer {
  final accounts = <String, _Account>{}; // by email
  final profiles = <String, ({String name, String email, String phone})>{};
  final households = <String, String>{}; // id -> name
  final memberships = <FakeMembership>[];
  final invites = <String, _Invite>{}; // by code
  final resetRequests = <String>[];

  /// Saved push tokens: token -> user id (the `device_tokens` table).
  final deviceTokens = <String, String>{};

  /// The app language saved with each token (`device_tokens.language`).
  final tokenLanguages = <String, String>{};

  /// Every call fails with "no connection" while true.
  bool offline = false;

  /// Sign-up needs an email confirmation (the Supabase default).
  bool confirmEmail = false;

  int _next = 0;
  String _id(String prefix) => '$prefix-${++_next}';

  void _online() {
    if (offline) throw const AppException(AppError.noConnection);
  }

  /// A new phone signed out, using this server.
  Backend phone() {
    final auth = FakeAuthGateway(this);
    return Backend(
      auth: auth,
      household: FakeHouseholdRemote(this, auth),
      devices: FakeDeviceTokenRemote(this, auth),
    );
  }

  List<FakeMembership> membersOf(String householdId) =>
      memberships.where((m) => m.householdId == householdId).toList();

  MemberRole? roleOf(String householdId, String userId) {
    for (final m in memberships) {
      if (m.householdId == householdId && m.userId == userId) return m.role;
    }
    return null;
  }
}

class _Account {
  _Account(this.id, this.password);
  final String id;
  final String password;
}

class FakeMembership {
  FakeMembership(this.householdId, this.userId, this.role, this.order);
  final String householdId;
  final String userId;
  MemberRole role;
  final int order;
}

class _Invite {
  _Invite(this.householdId, this.role);
  final String householdId;
  final MemberRole role;
  String? usedBy;
}

class FakeAuthGateway implements AuthGateway {
  FakeAuthGateway(this.server);

  final FakeServer server;
  AccountUser? _user;

  @override
  AccountUser? get currentUser => _user;

  @override
  Future<AccountUser> signIn({
    required String email,
    required String password,
  }) async {
    server._online();
    final account = server.accounts[email];
    if (account == null || account.password != password) {
      throw const AppException(AppError.wrongPassword);
    }
    return _user = _userOf(account.id);
  }

  @override
  Future<AccountUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    server._online();
    if (server.accounts.containsKey(email)) {
      throw const AppException(AppError.emailTaken);
    }
    if (password.length < 6) throw const AppException(AppError.weakPassword);
    final id = server._id('user');
    server.accounts[email] = _Account(id, password);
    server.profiles[id] = (name: name, email: email, phone: '');
    if (server.confirmEmail) {
      throw const AppException(AppError.emailNotConfirmed);
    }
    return _user = _userOf(id);
  }

  @override
  Future<void> signOut() async => _user = null;

  @override
  Future<void> sendPasswordReset(String email) async {
    server._online();
    server.resetRequests.add(email);
  }

  AccountUser _userOf(String id) {
    final p = server.profiles[id]!;
    return AccountUser(id: id, email: p.email, name: p.name);
  }
}

/// The `device_tokens` rules: each account sees and changes only its own
/// tokens (a token saved by another account can't be taken over).
class FakeDeviceTokenRemote implements DeviceTokenRemote {
  FakeDeviceTokenRemote(this.server, this.auth);

  final FakeServer server;
  final FakeAuthGateway auth;

  @override
  Future<void> save(
    String token, {
    String platform = 'android',
    String language = 'en',
  }) async {
    final uid = auth.currentUser?.id;
    if (uid == null) return;
    server._online();
    final owner = server.deviceTokens[token];
    if (owner != null && owner != uid) {
      throw const AppException(AppError.notAllowed);
    }
    server.deviceTokens[token] = uid;
    server.tokenLanguages[token] = language;
  }

  @override
  Future<void> remove(String token) async {
    final uid = auth.currentUser?.id;
    if (uid == null) return;
    server._online();
    if (server.deviceTokens[token] == uid) server.deviceTokens.remove(token);
  }
}

class FakeHouseholdRemote implements HouseholdRemote {
  FakeHouseholdRemote(this.server, this.auth);

  final FakeServer server;
  final FakeAuthGateway auth;

  String get _uid =>
      auth.currentUser?.id ?? (throw const AppException(AppError.notAllowed));

  @override
  Future<String?> currentHouseholdId(String userId) async {
    server._online();
    final mine = server.memberships.where((m) => m.userId == userId).toList()
      ..sort((a, b) => b.order.compareTo(a.order));
    return mine.isEmpty ? null : mine.first.householdId;
  }

  @override
  Future<String> createHousehold({
    required String userId,
    required String name,
  }) async {
    server._online();
    if (userId != _uid) throw const AppException(AppError.notAllowed);
    final id = server._id('household');
    server.households[id] = name;
    server.memberships
        .add(FakeMembership(id, userId, MemberRole.owner, server._next++));
    return id;
  }

  @override
  Future<RemoteHousehold> fetchHousehold(String householdId) async {
    server._online();
    final role = server.roleOf(householdId, _uid);
    if (role == null) throw const AppException(AppError.notAllowed);
    final canSeeInvites = role != MemberRole.member;
    return RemoteHousehold(
      id: householdId,
      name: server.households[householdId]!,
      members: [
        for (final m in server.membersOf(householdId))
          RemoteMember(
            userId: m.userId,
            role: m.role,
            name: server.profiles[m.userId]!.name,
            email: server.profiles[m.userId]!.email,
            phone: server.profiles[m.userId]!.phone,
          ),
      ],
      usedInvites: {
        if (canSeeInvites)
          for (final e in server.invites.entries)
            if (e.value.householdId == householdId && e.value.usedBy != null)
              e.key: e.value.usedBy!,
      },
    );
  }

  @override
  Future<String> createInvite({
    required String householdId,
    required String userId,
    required MemberRole role,
  }) async {
    server._online();
    final mine = server.roleOf(householdId, _uid);
    if (mine == null || mine == MemberRole.member) {
      throw const AppException(AppError.notAllowed);
    }
    final code = 'DARNA-T${server.invites.length + 1}';
    server.invites[code] = _Invite(householdId, role);
    return code;
  }

  @override
  Future<String> joinWithCode(String code) async {
    server._online();
    final invite = server.invites[code.trim()];
    if (invite == null || invite.usedBy != null) {
      throw const AppException(AppError.invalidCode);
    }
    if (server.roleOf(invite.householdId, _uid) == null) {
      server.memberships.add(
          FakeMembership(invite.householdId, _uid, invite.role, server._next++));
    }
    invite.usedBy = _uid;
    return invite.householdId;
  }

  @override
  Future<void> deleteIfAlone({
    required String householdId,
    required String userId,
  }) async {
    server._online();
    final members = server.membersOf(householdId);
    if (members.length == 1 && members.single.userId == userId) {
      server.households.remove(householdId);
      server.memberships.removeWhere((m) => m.householdId == householdId);
    }
  }

  @override
  Future<void> updateProfile({
    required String userId,
    required String name,
    required String phone,
  }) async {
    server._online();
    if (userId != _uid) throw const AppException(AppError.notAllowed);
    final p = server.profiles[userId]!;
    server.profiles[userId] = (name: name, email: p.email, phone: phone);
  }
}
