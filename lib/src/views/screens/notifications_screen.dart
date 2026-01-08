import 'package:flutter/material.dart';
import 'package:paw_prints/utils/app_colors.dart';
import 'package:paw_prints/services/notification_service.dart';
import 'package:paw_prints/services/payment_service.dart';
import 'package:paw_prints/src/views/screens/payment_screen.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _handleNotificationTap(BuildContext context, Map<String, dynamic> data) {
    final type = data['type'] as String?;
    final notificationData = data['data'] as Map<String, dynamic>?;

    if (type == 'adoption_approved' && notificationData != null) {
      // Navigate to payment screen
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId != null) {
        // Fetch pet price from Firestore
        _navigateToPayment(context, notificationData, currentUserId);
      }
    }
  }

  Future<void> _navigateToPayment(
    BuildContext context,
    Map<String, dynamic> notificationData,
    String currentUserId,
  ) async {
    // Get pet details to retrieve price
    final paymentService = PaymentService();
    final requestDetails = await paymentService.getRequestDetails(
      notificationData['requestId'],
    );

    if (requestDetails == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not load request details'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Get pet price from pets collection
    int adoptionFee = 0;
    try {
      final petDoc = await FirebaseFirestore.instance
          .collection('pets')
          .doc(notificationData['petId'])
          .get();
      if (petDoc.exists) {
        adoptionFee = (petDoc.data()?['price'] ?? 0) as int;
      }
    } catch (e) {
      // Continue with 0 fee if error
    }

    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PaymentScreen(
            requestId: notificationData['requestId'],
            petId: notificationData['petId'],
            petName: notificationData['petName'] ?? 'Pet',
            petImage: notificationData['petImage'] ?? '',
            adoptionFee: adoptionFee,
            adopterId: currentUserId,
            ownerId: notificationData['ownerId'] ?? '',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: TextStyle(fontFamily: 'Ubuntu', fontSize: 24.0, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).iconTheme.color),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10.0),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: NotificationService.getNotificationsStream(FirebaseAuth.instance.currentUser!.uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            'Error loading notifications:\n${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Text(
                          'No notifications yet.',
                          style: TextStyle(fontFamily: 'Ubuntu', fontSize: 16.0, color: AppColors.madiGrey),
                        ),
                      );
                    }

                    final docs = snapshot.data!.docs;

                    // Filter out future notifications
                    final now = DateTime.now();
                    final pastNotifications = docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final Timestamp? timestamp = data['timestamp'] as Timestamp?;
                      if (timestamp == null) return true;
                      return timestamp.toDate().isBefore(now);
                    }).toList();

                    if (pastNotifications.isEmpty) {
                      return Center(
                        child: Text(
                          'No notifications yet.',
                          style: TextStyle(fontFamily: 'Ubuntu', fontSize: 16.0, color: AppColors.madiGrey),
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: pastNotifications.length,
                      itemBuilder: (context, index) {
                        final data = pastNotifications[index].data() as Map<String, dynamic>;
                        final Timestamp? timestamp = data['timestamp'] as Timestamp?;
                        final type = data['type'] as String?;

                        final notification = AppNotification(
                          title: data['title'] ?? 'Notification',
                          body: data['body'] ?? '',
                          timestamp: timestamp?.toDate() ?? DateTime.now(),
                        );

                        return _buildNotificationCard(context, notification, data, type);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    AppNotification notification,
    Map<String, dynamic> fullData,
    String? type,
  ) {
    final isActionable = type == 'adoption_approved';

    return GestureDetector(
      onTap: isActionable ? () => _handleNotificationTap(context, fullData) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
          border: isActionable ? Border.all(color: AppColors.madiBlue, width: 2) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: isActionable ? Colors.green.withValues(alpha: 0.15) : AppColors.madiBlue.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isActionable ? Icons.check_circle : Icons.notifications_active,
                color: isActionable ? Colors.green : AppColors.madiBlue,
                size: 28,
              ),
            ),
            const SizedBox(width: 16.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: TextStyle(fontFamily: 'Ubuntu', fontSize: 18.0, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    notification.body,
                    style: TextStyle(fontFamily: 'Ubuntu', fontSize: 14.0, color: Theme.of(context).textTheme.bodyMedium?.color ?? AppColors.madiGrey),
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MMM d, h:mm a').format(notification.timestamp),
                        style: TextStyle(fontFamily: 'Ubuntu', fontSize: 12.0, color: AppColors.madiGrey, fontWeight: FontWeight.w500),
                      ),
                      if (isActionable)
                        Text(
                          'Tap to proceed →',
                          style: TextStyle(
                            fontFamily: 'Ubuntu',
                            fontSize: 12.0,
                            color: AppColors.madiBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
