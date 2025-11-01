class UserProfile {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });
}
