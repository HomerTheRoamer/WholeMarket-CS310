class UserProfile {
  final String userId;
  final String ownerName;
  final String storeName;

  const UserProfile({
    required this.userId,
    required this.ownerName,
    required this.storeName,
  });

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    return UserProfile(
      userId: uid,
      ownerName: map['ownerName']?.toString() ?? '',
      storeName: map['storeName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'ownerName': ownerName,
    'storeName': storeName,
  };
}
