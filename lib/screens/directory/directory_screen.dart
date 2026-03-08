import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/listing_model.dart';
import '../../providers/listing_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/listing_card.dart';
import '../listings/listing_detail_screen.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ListingProvider>().subscribeToAllListings();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters(ListingProvider provider) {
    _searchCtrl.clear();
    provider.setSearch('');
    provider.setCategory('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kigali City'),
        actions: [
          Consumer<ListingProvider>(
            builder: (context, provider, _) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: () => _clearFilters(provider),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: kGold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.filter_list_off, color: kGold, size: 20),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<ListingProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchCtrl,
                  style: const TextStyle(color: kTextLight),
                  onChanged: provider.setSearch,
                  decoration: const InputDecoration(
                    hintText: 'Search for a service',
                    prefixIcon: Icon(Icons.search, color: kTextMuted),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: kCategories.length,
                  itemBuilder: (context, i) {
                    final cat = kCategories[i];
                    final selected = provider.selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) {
                          // Toggle — clicking selected category deselects it
                          provider.setCategory(selected ? '' : cat);
                        },
                        backgroundColor: kCardBg,
                        selectedColor: kGold.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: selected ? kGold : kTextMuted,
                          fontSize: 12,
                        ),
                        side: BorderSide(
                          color: selected ? kGold : Colors.transparent,
                        ),
                        checkmarkColor: kGold,
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Row(
                  children: [
                    Text('Near You',
                        style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    Text(
                      '${provider.filteredListings.length} results',
                      style: const TextStyle(color: kTextMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (provider.loading)
                const Expanded(
                    child: Center(
                        child: CircularProgressIndicator(color: kGold)))
              else if (provider.filteredListings.isEmpty)
                const Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, color: kTextMuted, size: 48),
                        SizedBox(height: 12),
                        Text('No listings found',
                            style: TextStyle(color: kTextMuted)),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: provider.filteredListings.length,
                    itemBuilder: (context, i) {
                      final listing = provider.filteredListings[i];
                      return ListingCard(
                        listing: listing,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ListingDetailScreen(listing: listing),
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right,
                            color: kTextMuted),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}