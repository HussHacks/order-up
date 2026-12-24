class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String profileImageUrl;
  final DateTime createdAt;
  final List<String> favoriteProductIds;
  final List<String> orderIds;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.profileImageUrl,
    required this.createdAt,
    this.favoriteProductIds = const [],
    this.orderIds = const [],
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> map) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
      createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
      favoriteProductIds: List<String>.from(map['favoriteProductIds'] ?? []),
      orderIds: List<String>.from(map['orderIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt,
      'favoriteProductIds': favoriteProductIds,
      'orderIds': orderIds,
    };
  }

  UserModel copyWith({
    String? name,
    String? phone,
    String? address,
    String? profileImageUrl,
    List<String>? favoriteProductIds,
    List<String>? orderIds,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      favoriteProductIds: favoriteProductIds ?? this.favoriteProductIds,
      orderIds: orderIds ?? this.orderIds,
    );
  }
}