import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/models.dart';

class AppStore extends ChangeNotifier {
  static final AppStore _instance = AppStore._internal();
  factory AppStore() => _instance;
  AppStore._internal() {
    _initListeners();
  }

  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  List<Apartment> _apartments = [];
  List<RentalRequest> _requests = [];
  UserProfile? _currentUserProfile;

  List<Apartment> get apartments => _apartments;
  List<RentalRequest> get requests => _requests;
  UserProfile? get currentUserProfile => _currentUserProfile;

  // Calculate Owner Balance (90% of accepted requests)
  double get ownerBalance {
    if (_currentUserProfile == null) return 0.0;
    double total = 0.0;
    for (var req in _requests) {
      if (req.ownerId == _currentUserProfile!.name &&
          req.status == 'accepted') {
        // Using name as ID for simplicity in this demo
        total += req.agreedPrice * 0.90;
      }
    }
    return total;
  }

  void _initListeners() {
    // Listen to Apartments
    _db.child('apartments').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        _apartments = data.entries.map((e) {
          final map = Map<String, dynamic>.from(e.value as Map);
          return Apartment(
            id: e.key,
            title: map['title'] ?? '',
            description: map['description'] ?? '',
            price: (map['price'] as num?)?.toDouble() ?? 0.0,
            location: map['location'] ?? '',
            imageUrls: List<String>.from(map['imageUrls'] ?? []),
            ownerName: map['ownerName'] ?? '',
            ownerPhone: map['ownerPhone'] ?? '',
            ownerId: map['ownerId'] ?? '',
          );
        }).toList();
      } else {
        _apartments = [];
      }
      notifyListeners();
    });

    // Listen to Requests (for Owner Dashboard and Seeker MyRequests)
    _db.child('requests').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null && data is Map) {
        _requests = data.entries.map((e) {
          final map = Map<String, dynamic>.from(e.value as Map);
          return RentalRequest(
            id: e.key,
            apartmentId: map['apartmentId'] ?? '',
            apartmentTitle: map['apartmentTitle'] ?? '',
            seekerName: map['seekerName'] ?? '',
            seekerPhone: map['seekerPhone'] ?? '',
            numberOfPersons: (map['numberOfPersons'] as num?)?.toInt() ?? 1,
            status: map['status'] ?? 'pending',
            timestamp: map['timestamp'],
            agreedPrice: (map['agreedPrice'] as num?)?.toDouble() ?? 0.0,
            ownerId: map['ownerId'] ?? '',
          );
        }).toList();
        // Sort by newest first
        _requests.sort(
          (a, b) => (b.timestamp ?? '').compareTo(a.timestamp ?? ''),
        );
      } else {
        _requests = [];
      }
      notifyListeners();
    });
  }

  Future<void> addApartment(Apartment apartment) async {
    final newRef = _db.child('apartments').push();
    await newRef.set({
      'title': apartment.title,
      'description': apartment.description,
      'price': apartment.price,
      'location': apartment.location,
      'imageUrls': apartment.imageUrls,
      'ownerName': apartment.ownerName,
      'ownerPhone': apartment.ownerPhone,
      'ownerId':
          _currentUserProfile?.name ??
          '', // Using name as ID for demo simplicity
    });
  }

  Future<void> addRequest(RentalRequest request) async {
    final apartment = _apartments.firstWhere(
      (a) => a.id == request.apartmentId,
      orElse: () => Apartment(
        id: '',
        title: 'Unknown',
        description: '',
        price: 0,
        location: '',
        imageUrls: [],
        ownerName: '',
        ownerPhone: '',
        ownerId: '',
      ),
    );

    final newRef = _db.child('requests').push();
    await newRef.set({
      'apartmentId': request.apartmentId,
      'seekerName': request.seekerName,
      'seekerPhone': request.seekerPhone,
      'numberOfPersons': request.numberOfPersons,
      'status': 'pending',
      'timestamp': DateTime.now().toIso8601String(),
      'apartmentTitle': apartment.title,
      'agreedPrice': apartment.price,
      'ownerId': apartment.ownerId, // Store owner ID to link transaction
    });
  }

  void updateUserProfile(UserProfile profile) {
    _currentUserProfile = profile;
    notifyListeners();
  }

  void initMockData() {
    // No longer needed
  }
}
