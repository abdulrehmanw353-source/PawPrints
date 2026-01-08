// lib/src/views/screens/category_pets_screen.dart
import 'package:flutter/material.dart';
import 'package:paw_prints/utils/app_colors.dart';
import 'package:paw_prints/src/views/widgets/pet_card.dart';
import 'package:paw_prints/services/pet_service.dart';

class CategoryPetsScreen extends StatefulWidget {
  final String? categoryName;

  const CategoryPetsScreen({super.key, this.categoryName});

  @override
  State<CategoryPetsScreen> createState() => _CategoryPetsScreenState();
}

class _CategoryPetsScreenState extends State<CategoryPetsScreen> {
  final PetService _petService = PetService();
  String? _selectedCategory;

  final List<String> _categories = ['All', 'Dog', 'Cat', 'Bird', 'Rabbit', 'Fish', 'Other'];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categoryName ?? 'All';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.categoryName != null ? '${widget.categoryName} Pets' : 'All Pets',
          style: TextStyle(
            fontFamily: 'Ubuntu',
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Category Filter Chips
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    selectedColor: AppColors.madiBlue,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // Pets List
          Expanded(
            child: StreamBuilder<List<Pet>>(
              stream: _selectedCategory == 'All' || _selectedCategory == null
                  ? _petService.getPets()
                  : _petService.getPetsByCategory(_selectedCategory!),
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.pets, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No ${_selectedCategory?.toLowerCase() ?? ''} pets available',
                          style: TextStyle(color: Colors.grey[400], fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }

                final pets = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: pets.length,
                  itemBuilder: (context, index) {
                    return PetCard(pet: pets[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
