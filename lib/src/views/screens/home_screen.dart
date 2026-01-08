// lib/src/views/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:paw_prints/utils/app_colors.dart';
import 'package:paw_prints/src/views/screens/category_pets_screen.dart';
import 'package:paw_prints/src/views/widgets/pet_card.dart';
import 'package:paw_prints/src/views/screens/notifications_screen.dart';
import 'package:paw_prints/services/pet_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PetService _petService = PetService();
  final user = FirebaseAuth.instance.currentUser;

  // Pet categories
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Dog', 'icon': Icons.pets},
    {'name': 'Cat', 'icon': Icons.catching_pokemon},
    {'name': 'Bird', 'icon': Icons.flutter_dash},
    {'name': 'Other', 'icon': Icons.cruelty_free},
  ];

  @override
  Widget build(BuildContext context) {
    final userName = user?.displayName ?? 'Pet Lover';
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20.0),
                // Header Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(fontFamily: 'Ubuntu', fontSize: 24.0, fontWeight: FontWeight.bold),
                            children: [
                              TextSpan(
                                text: 'Hello, ',
                                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                              ),
                              TextSpan(
                                text: '$userName ',
                                style: TextStyle(color: AppColors.madiBlue),
                              ),
                              WidgetSpan(
                                child: Image.asset(
                                  'assets/images/icon.png',
                                  height: 24,
                                  width: 24,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          'Find your new best friend!',
                          style: TextStyle(fontFamily: 'Ubuntu', fontSize: 14.0, color: Colors.grey[400], fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                    // Notification Bell
                    Container(
                      decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
                      child: IconButton(
                        icon: Icon(Icons.notifications_outlined, color: Theme.of(context).iconTheme.color, size: 28),
                        onPressed: () {
                          Navigator.of(context).push(MaterialPageRoute(builder: (context) => const NotificationsScreen()));
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30.0),

                // Pet Categories
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _categories.map((category) {
                    return _buildCategoryCard(category['name'], category['icon']);
                  }).toList(),
                ),
                const SizedBox(height: 30.0),

                // Featured Pets Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Featured Pets',
                      style: TextStyle(fontFamily: 'Ubuntu', fontSize: 20.0, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const CategoryPetsScreen(categoryName: null)));
                      },
                      child: Text(
                        'See all',
                        style: TextStyle(fontFamily: 'Ubuntu', fontSize: 16.0, fontWeight: FontWeight.w600, color: AppColors.madiBlue),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16.0),

                // Featured Pets List with StreamBuilder
                StreamBuilder<List<Pet>>(
                  stream: _petService.getFeaturedPets(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Column(
                          children: [
                            Icon(Icons.pets, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No pets available yet',
                              style: TextStyle(color: Colors.grey[400], fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Be the first to list a pet for adoption!',
                              style: TextStyle(color: Colors.grey[500], fontSize: 14),
                            ),
                          ],
                        ),
                      );
                    }

                    final pets = snapshot.data!;
                    return Column(
                      children: pets.map((pet) {
                        return PetCard(pet: pet);
                      }).toList(),
                    );
                  },
                ),
                const SizedBox(height: 20.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Category Card Widget
  Widget _buildCategoryCard(String name, IconData icon) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => CategoryPetsScreen(categoryName: name)));
      },
      child: Column(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), spreadRadius: 2, blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Icon(icon, size: 35, color: Theme.of(context).iconTheme.color),
          ),
          const SizedBox(height: 8.0),
          Text(
            name,
            style: TextStyle(fontFamily: 'Ubuntu', fontSize: 12.0, fontWeight: FontWeight.w500, color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
        ],
      ),
    );
  }
}
