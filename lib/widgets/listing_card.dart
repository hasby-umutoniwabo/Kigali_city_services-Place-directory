import 'package:flutter/material.dart';
import '../models/listing_model.dart';
import '../utils/theme.dart';

class ListingCard extends StatelessWidget {
  final ListingModel listing;
  final VoidCallback onTap;
  final Widget? trailing;

  const ListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: kGold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_categoryIcon(listing.category),
                  color: kGold, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(listing.name,
                      style: const TextStyle(
                          color: kTextLight,
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(listing.category,
                      style: const TextStyle(color: kGold, fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: kGold, size: 14),
                      const SizedBox(width: 4),
                      Text(listing.rating.toStringAsFixed(1),
                          style: const TextStyle(
                              color: kTextLight, fontSize: 12)),
                      const SizedBox(width: 8),
                      const Icon(Icons.location_on_outlined,
                          color: kTextMuted, size: 12),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(listing.address,
                            style: const TextStyle(
                                color: kTextMuted, fontSize: 12),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Hospital':
        return Icons.local_hospital_outlined;
      case 'Police Station':
        return Icons.local_police_outlined;
      case 'Library':
        return Icons.local_library_outlined;
      case 'Restaurant':
        return Icons.restaurant_outlined;
      case 'Café':
        return Icons.coffee_outlined;
      case 'Park':
        return Icons.park_outlined;
      case 'Tourist Attraction':
        return Icons.tour_outlined;
      case 'Pharmacy':
        return Icons.medication_outlined;
      case 'School':
        return Icons.school_outlined;
      case 'Bank':
        return Icons.account_balance_outlined;
      default:
        return Icons.place_outlined;
    }
  }
}