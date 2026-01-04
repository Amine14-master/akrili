class UserProfile {
  final String name;
  final String phone;
  final String email;
  final double balance; // Track owner earnings

  UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    this.balance = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {'name': name, 'phone': phone, 'email': email, 'balance': balance};
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class Apartment {
  final String id;
  final String title;
  final String description;
  final double price;
  final String location;
  final List<String> imageUrls;
  final String ownerName;
  final String ownerPhone;
  final String ownerId; // Link to the owner's profile

  Apartment({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.location,
    required this.imageUrls,
    required this.ownerName,
    required this.ownerPhone,
    required this.ownerId,
  });
}

class RentalRequest {
  final String id;
  final String apartmentId;
  final String apartmentTitle;
  final String seekerName;
  final String seekerPhone;
  final int numberOfPersons;
  final String status; // pending, accepted, declined
  final String? timestamp;
  final double agreedPrice; // Price at the time of request
  final String ownerId; // To easily filter for owners

  RentalRequest({
    required this.id,
    required this.apartmentId,
    this.apartmentTitle = '',
    required this.seekerName,
    required this.seekerPhone,
    required this.numberOfPersons,
    this.status = 'pending',
    this.timestamp,
    this.agreedPrice = 0.0,
    this.ownerId = '',
  });
}
