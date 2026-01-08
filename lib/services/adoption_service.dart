import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:paw_prints/services/notification_service.dart';

class AdoptionRequest {
  final String id;
  final String petId;
  final String petName;
  final String petImage;
  final String adopterId;     // User requesting adoption
  final String adopterName;
  final String adopterEmail;
  final String ownerId;       // Pet owner
  final String message;       // Optional message from adopter
  final String status;        // Pending, Approved, Rejected
  final DateTime createdAt;

  AdoptionRequest({
    required this.id,
    required this.petId,
    required this.petName,
    required this.petImage,
    required this.adopterId,
    required this.adopterName,
    required this.adopterEmail,
    required this.ownerId,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  factory AdoptionRequest.fromMap(Map<String, dynamic> map, String id) {
    return AdoptionRequest(
      id: id,
      petId: map['petId'] ?? '',
      petName: map['petName'] ?? 'Unknown Pet',
      petImage: map['petImage'] ?? '',
      adopterId: map['adopterId'] ?? '',
      adopterName: map['adopterName'] ?? 'Unknown',
      adopterEmail: map['adopterEmail'] ?? '',
      ownerId: map['ownerId'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'Pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'petId': petId,
      'petName': petName,
      'petImage': petImage,
      'adopterId': adopterId,
      'adopterName': adopterName,
      'adopterEmail': adopterEmail,
      'ownerId': ownerId,
      'message': message,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

class AdoptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Submit an adoption request
  Future<Map<String, dynamic>> submitRequest({
    required String petId,
    required String petName,
    required String petImage,
    required String adopterId,
    required String adopterName,
    required String adopterEmail,
    required String ownerId,
    String message = '',
  }) async {
    try {
      // Check if user already has a pending request for this pet
      final existing = await _firestore
          .collection('adoption_requests')
          .where('petId', isEqualTo: petId)
          .where('adopterId', isEqualTo: adopterId)
          .where('status', isEqualTo: 'Pending')
          .get();

      if (existing.docs.isNotEmpty) {
        return {'success': false, 'message': 'You already have a pending request for this pet'};
      }

      final docRef = await _firestore.collection('adoption_requests').add({
        'petId': petId,
        'petName': petName,
        'petImage': petImage,
        'adopterId': adopterId,
        'adopterName': adopterName,
        'adopterEmail': adopterEmail,
        'ownerId': ownerId,
        'message': message,
        'status': 'Pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Notify the pet owner
      await NotificationService.saveNotificationToFirestore(
        ownerId,
        'New Adoption Request 🐾',
        '$adopterName wants to adopt $petName!',
      );

      return {'success': true, 'message': 'Adoption request submitted successfully', 'requestId': docRef.id};
    } catch (e) {
      return {'success': false, 'message': 'Failed to submit request: $e'};
    }
  }

  // Get my adoption requests (as adopter)
  Stream<List<AdoptionRequest>> getMyRequests(String userId) {
    return _firestore
        .collection('adoption_requests')
        .where('adopterId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final requests = snapshot.docs.map((doc) {
        return AdoptionRequest.fromMap(doc.data(), doc.id);
      }).toList();
      requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return requests;
    });
  }

  // Get requests for my pets (as owner)
  Stream<List<AdoptionRequest>> getRequestsForMyPets(String userId) {
    return _firestore
        .collection('adoption_requests')
        .where('ownerId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      final requests = snapshot.docs.map((doc) {
        return AdoptionRequest.fromMap(doc.data(), doc.id);
      }).toList();
      requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return requests;
    });
  }

  // Approve adoption request
  Future<Map<String, dynamic>> approveRequest(String requestId, String petId) async {
    try {
      // Get request details for notification
      final requestDoc = await _firestore.collection('adoption_requests').doc(requestId).get();
      final requestData = requestDoc.data();

      if (requestData == null) {
        return {'success': false, 'message': 'Request not found'};
      }

      // Update request status
      await _firestore.collection('adoption_requests').doc(requestId).update({
        'status': 'Approved',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Don't mark pet as adopted yet - wait for payment confirmation
      // Pet will be marked as adopted when buyer confirms payment

      // Reject all other pending requests for this pet
      final otherRequests = await _firestore
          .collection('adoption_requests')
          .where('petId', isEqualTo: petId)
          .where('status', isEqualTo: 'Pending')
          .get();

      for (var doc in otherRequests.docs) {
        if (doc.id != requestId) {
          await doc.reference.update({'status': 'Rejected'});
        }
      }

      // Notify the adopter with routing data for payment screen
      await NotificationService.saveNotificationToFirestore(
        requestData['adopterId'],
        'Request Approved! 🎉',
        'Your adoption request for ${requestData['petName']} has been approved! Tap to proceed to payment.',
        type: 'adoption_approved',
        data: {
          'requestId': requestId,
          'petId': petId,
          'petName': requestData['petName'],
          'petImage': requestData['petImage'],
          'ownerId': requestData['ownerId'],
        },
      );

      return {'success': true, 'message': 'Adoption request approved'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to approve request: $e'};
    }
  }

  // Reject adoption request
  Future<Map<String, dynamic>> rejectRequest(String requestId) async {
    try {
      await _firestore.collection('adoption_requests').doc(requestId).update({
        'status': 'Rejected',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'message': 'Adoption request rejected'};
    } catch (e) {
      return {'success': false, 'message': 'Failed to reject request: $e'};
    }
  }

  // Cancel my adoption request
  Future<void> cancelRequest(String requestId) async {
    await _firestore.collection('adoption_requests').doc(requestId).delete();
  }

  // Delete an adoption request
  Future<void> deleteRequest(String requestId) async {
    await _firestore.collection('adoption_requests').doc(requestId).delete();
  }
}
