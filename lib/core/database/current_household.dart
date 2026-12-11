import 'package:darna_app/core/database/seed_data.dart';

/// Which household on this device the repositories read and write.
///
/// The demo always uses the one demo household. With real accounts, every
/// account that signs in on the device has its own household space (its
/// members, bills, payments and tasks), and sign-in switches [id] to it.
/// The bills, tasks and family repositories share one instance.
class CurrentHousehold {
  CurrentHousehold([this.id = SeedData.householdId]);

  String id;
}
