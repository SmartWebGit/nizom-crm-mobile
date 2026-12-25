/// User roles. Values match the web's `Role` enum and the `role` claim of the JWT.
enum Role {
  superAdmin('SuperAdmin'),
  admin('Admin'),
  manager('Manager'),
  mentor('Mentor'),
  student('Student'),
  parent('Parent'),
  user('User');

  const Role(this.claim);

  /// The string the backend uses for this role.
  final String claim;

  static Role? fromClaim(String? value) {
    for (final role in values) {
      if (role.claim == value) return role;
    }
    return null;
  }
}
