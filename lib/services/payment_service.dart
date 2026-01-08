// lib/services/payment_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:paw_prints/services/notification_service.dart';

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Confirm payment for an adoption request (Cash on Delivery)
  Future<Map<String, dynamic>> confirmPayment({
    required String requestId,
    required String petId,
    required String petName,
    required String adopterId,
    required String ownerId,
  }) async {
    try {
      // Update adoption request status to 'Paid'
      await _firestore.collection('adoption_requests').doc(requestId).update({
        'status': 'Paid',
        'paymentMethod': 'Cash on Delivery',
        'paymentConfirmedAt': FieldValue.serverTimestamp(),
      });

      // Mark pet as adopted
      await _firestore.collection('pets').doc(petId).update({
        'isAdopted': true,
      });

      // Notify the owner about successful payment confirmation
      await NotificationService.saveNotificationToFirestore(
        ownerId,
        'Payment Confirmed! 💰',
        'The adoption of $petName has been confirmed with Cash on Delivery payment.',
        type: 'payment_confirmed',
        data: {'requestId': requestId, 'petId': petId},
      );

      // Notify the adopter
      await NotificationService.saveNotificationToFirestore(
        adopterId,
        'Order Confirmed! 🎉',
        'Your adoption of $petName is confirmed. The owner will contact you for delivery.',
        type: 'order_confirmed',
        data: {'requestId': requestId, 'petId': petId},
      );

      return {
        'success': true,
        'message': 'Payment confirmed successfully! The owner will contact you for delivery.',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to confirm payment: $e',
      };
    }
  }

  /// Get adoption request details by ID
  Future<Map<String, dynamic>?> getRequestDetails(String requestId) async {
    try {
      final doc = await _firestore.collection('adoption_requests').doc(requestId).get();
      if (doc.exists) {
        return {'id': doc.id, ...doc.data()!};
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
