import 'package:cloud_firestore/cloud_firestore.dart';

class Pet {
  final String id;
  final String name;
  final String category;    // Cat, Dog, Bird, Rabbit, Fish, Other
  final String breed;
  final String gender;
  final String age;         // "2 years", "6 months"
  final double weight;
  final int price;          // Adoption fee
  final String image;
  final String description;
  final String location;
  final String ownerId;     // User who listed the pet
  final DateTime createdAt;
  final bool isAdopted;

  Pet({
    required this.id,
    required this.name,
    required this.category,
    required this.breed,
    required this.gender,
    required this.age,
    required this.weight,
    required this.price,
    required this.image,
    required this.description,
    required this.location,
    required this.ownerId,
    required this.createdAt,
    this.isAdopted = false,
  });

  factory Pet.fromMap(Map<String, dynamic> map, String id) {
    return Pet(
      id: id,
      name: map['name'] ?? 'Unknown Pet',
      category: map['category'] ?? 'Other',
      breed: map['breed'] ?? 'Mixed',
      gender: map['gender'] ?? 'Unknown',
      age: map['age'] ?? 'Unknown',
      weight: (map['weight'] is String ? double.tryParse(map['weight']) : (map['weight'] as num?)?.toDouble()) ?? 0.0,
      price: (map['price'] is String ? int.tryParse(map['price']) : (map['price'] as num?)?.toInt()) ?? 0,
      image: map['image'] ?? map['imageUrl'] ?? '',
      description: map['description'] ?? map['about'] ?? 'No description available.',
      location: map['location'] ?? 'Unknown location',
      ownerId: map['ownerId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isAdopted: map['isAdopted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'breed': breed,
      'gender': gender,
      'age': age,
      'weight': weight,
      'price': price,
      'image': image,
      'description': description,
      'location': location,
      'ownerId': ownerId,
      'createdAt': Timestamp.fromDate(createdAt),
      'isAdopted': isAdopted,
    };
  }
}

class PetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all available pets
  Stream<List<Pet>> getPets() {
    return _firestore
        .collection('pets')
        .where('isAdopted', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
      final pets = snapshot.docs.map((doc) {
        return Pet.fromMap(doc.data(), doc.id);
      }).toList();
      pets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return pets;
    });
  }

  // Get pets by category
  Stream<List<Pet>> getPetsByCategory(String category) {
    return _firestore
        .collection('pets')
        .where('category', isEqualTo: category)
        .where('isAdopted', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
      final pets = snapshot.docs.map((doc) {
        return Pet.fromMap(doc.data(), doc.id);
      }).toList();
      pets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return pets;
    });
  }

  // Get featured pets (for home screen)
  Stream<List<Pet>> getFeaturedPets() {
    return _firestore
        .collection('pets')
        .where('isAdopted', isEqualTo: false)
        .limit(10) // Increased limit since we sort client-side, but still good to cap
        .snapshots()
        .map((snapshot) {
      final pets = snapshot.docs.map((doc) {
        return Pet.fromMap(doc.data(), doc.id);
      }).toList();
      pets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      // Return top 5 after sorting
      return pets.take(5).toList();
    });
  }

  // Get single pet by ID
  Future<Pet?> getPetById(String id) async {
    final doc = await _firestore.collection('pets').doc(id).get();
    if (doc.exists) {
      return Pet.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  // Add a new pet listing
  Future<Map<String, dynamic>> addPet(Pet pet) async {
    try {
      final docRef = await _firestore.collection('pets').add(pet.toMap());
      return {'success': true, 'message': 'Pet listed successfully', 'petId': docRef.id};
    } catch (e) {
      return {'success': false, 'message': 'Failed to list pet: $e'};
    }
  }

  // Update pet listing
  Future<Map<String, dynamic>> updatePet(String petId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('pets').doc(petId).update(data);
      return {'success': true, 'message': 'Pet updated successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to update pet: $e'};
    }
  }

  // Delete pet listing
  Future<void> deletePet(String petId) async {
    await _firestore.collection('pets').doc(petId).delete();
  }

  // Mark pet as adopted
  Future<void> markAsAdopted(String petId) async {
    await _firestore.collection('pets').doc(petId).update({'isAdopted': true});
  }

  // Get pets listed by a user
  Stream<List<Pet>> getMyListings(String userId) {
    return _firestore
        .collection('pets')
        .where('ownerId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final pets = snapshot.docs.map((doc) {
        return Pet.fromMap(doc.data(), doc.id);
      }).toList();
      pets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return pets;
    });
  }
}
