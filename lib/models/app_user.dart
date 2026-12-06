class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.emailVerified,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final bool emailVerified;

  String get friendlyName {
    final name = displayName?.trim();

    if (name != null && name.isNotEmpty) {
      return name;
    }

    final address = email?.trim();

    if (address != null && address.isNotEmpty) {
      return address.split('@').first;
    }

    return 'User';
  }

  String get identityLabel {
    final address = email?.trim();

    if (address != null && address.isNotEmpty) {
      return address;
    }

    return 'Signed in securely';
  }

  String get initials {
    final parts = friendlyName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList(growable: false);

    if (parts.isEmpty) {
      return 'U';
    }

    return parts.map((part) => part[0].toUpperCase()).join();
  }
}
