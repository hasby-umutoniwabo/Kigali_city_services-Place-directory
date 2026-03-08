import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/listing_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/listing_card.dart';
import 'listing_detail_screen.dart';
import 'listing_form_screen.dart';

class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<ap.AuthProvider>().firebaseUser?.uid;
      if (uid != null) {
        context.read<ListingProvider>().subscribeToUserListings(uid);
      }
    });
  }

  Future<void> _confirmDelete(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kCardBg,
        title: const Text('Delete Listing',
            style: TextStyle(color: kTextLight)),
        content: const Text(
            'Are you sure you want to delete this listing? This cannot be undone.',
            style: TextStyle(color: kTextMuted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: kTextMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await context.read<ListingProvider>().deleteListing(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kGold,
        foregroundColor: kNavy,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ListingFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: Consumer<ListingProvider>(
        builder: (context, provider, _) {
          if (provider.loading) {
            return const Center(
                child: CircularProgressIndicator(color: kGold));
          }
          if (provider.userListings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.post_add, color: kTextMuted, size: 64),
                  const SizedBox(height: 16),
                  const Text('No listings yet',
                      style:
                          TextStyle(color: kTextLight, fontSize: 18)),
                  const SizedBox(height: 8),
                  const Text('Tap + to add your first listing',
                      style: TextStyle(color: kTextMuted)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ListingFormScreen()),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Listing'),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.userListings.length,
            itemBuilder: (context, i) {
              final listing = provider.userListings[i];
              return ListingCard(
                listing: listing,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ListingDetailScreen(listing: listing),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: kGold),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ListingFormScreen(listing: listing),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent),
                      onPressed: () => _confirmDelete(listing.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}