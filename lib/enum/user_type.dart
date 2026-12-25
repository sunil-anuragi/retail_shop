enum UserType {
  owner,
  manager,
  cashier;

  static UserType fromString(String? value) => UserType.values.firstWhere(
    (e) => e.name == value,
    orElse: () => UserType.cashier,
  );

  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}
