// lib/src/views/widgets/pet_card.dart
import 'package:flutter/material.dart';
import 'package:paw_prints/utils/app_colors.dart';
import 'package:paw_prints/src/views/screens/pet_details_screen.dart';
import 'package:paw_prints/services/pet_service.dart';

class PetCard extends StatelessWidget {
  final Pet pet;

  const PetCard({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => PetDetailsScreen(pet: pet),
        ));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Pet Image
            ClipRRect(
              borderRadius: BorderRadius.circular(12.0),
              child: pet.image.isNotEmpty
                  ? Image.network(
                      pet.image,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                    )
                  : _buildPlaceholder(),
            ),
            const SizedBox(width: 16.0),
            // Pet Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          pet.name,
                          style: TextStyle(
                            fontFamily: 'Ubuntu',
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.titleLarge?.color,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getCategoryColor(pet.category),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          pet.category,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    '${pet.breed} • ${pet.gender}',
                    style: TextStyle(
                      fontFamily: 'Ubuntu',
                      fontSize: 14.0,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    children: [
                      Icon(Icons.cake_outlined, size: 16, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(
                        pet.age,
                        style: TextStyle(
                          fontFamily: 'Ubuntu',
                          fontSize: 12.0,
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          pet.location,
                          style: TextStyle(
                            fontFamily: 'Ubuntu',
                            fontSize: 12.0,
                            color: Colors.grey[500],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        pet.price > 0 ? '\$${pet.price} adoption fee' : 'Free adoption',
                        style: TextStyle(
                          fontFamily: 'Ubuntu',
                          fontSize: 14.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.madiBlue,
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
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

  Widget _buildPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: _getCategoryColor(pet.category).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Icon(
        _getCategoryIcon(pet.category),
        size: 40,
        color: _getCategoryColor(pet.category),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'dog':
        return Colors.orange;
      case 'cat':
        return Colors.purple;
      case 'bird':
        return Colors.teal;
      case 'rabbit':
        return Colors.pink;
      case 'fish':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'dog':
        return Icons.pets;
      case 'cat':
        return Icons.catching_pokemon;
      case 'bird':
        return Icons.flutter_dash;
      case 'rabbit':
        return Icons.cruelty_free;
      case 'fish':
        return Icons.water;
      default:
        return Icons.pets;
    }
  }
}
