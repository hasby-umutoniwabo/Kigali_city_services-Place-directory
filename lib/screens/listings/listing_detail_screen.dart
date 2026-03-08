import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/listing_model.dart';
import '../../utils/theme.dart';

class ListingDetailScreen extends StatelessWidget {
  final ListingModel listing;

  const ListingDetailScreen({super.key, required this.listing});

  Future<void> _launchNavigation() async {
    final lat = listing.latitude;
    final lng = listing.longitude;
    final name = Uri.encodeComponent(listing.name);
    final uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng&query_place_id=$name');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _callContact() async {
    final uri = Uri.parse('tel:${listing.contact}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final position = LatLng(listing.latitude, listing.longitude);

    return Scaffold(
      appBar: AppBar(
        title: Text(listing.name),
        leading: const BackButton(),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 220,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: position,
                  initialZoom: 15,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.kigali.kigaliDirectory',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: position,
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(listing.name,
                            style:
                                Theme.of(context).textTheme.titleLarge),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: kGold.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(listing.category,
                            style: const TextStyle(
                                color: kGold, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ...List.generate(
                          5,
                          (i) => Icon(
                                i < listing.rating.round()
                                    ? Icons.star
                                    : Icons.star_border,
                                color: kGold,
                                size: 18,
                              )),
                      const SizedBox(width: 8),
                      Text(
                          '${listing.rating} · ${listing.reviewCount} reviews',
                          style: const TextStyle(
                              color: kTextMuted, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(listing.description,
                      style: const TextStyle(
                          color: kTextMuted, height: 1.6, fontSize: 14)),
                  const SizedBox(height: 20),
                  _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: listing.address),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _callContact,
                    child: _InfoRow(
                        icon: Icons.phone_outlined,
                        text: listing.contact,
                        color: kGold),
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.map_outlined,
                    text:
                        '${listing.latitude.toStringAsFixed(4)}, ${listing.longitude.toStringAsFixed(4)}',
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _launchNavigation,
                      icon: const Icon(Icons.navigation_outlined),
                      label: const Text('Get Directions'),
                    ),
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _InfoRow({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color ?? kTextMuted, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style:
                  TextStyle(color: color ?? kTextMuted, fontSize: 14)),
        ),
      ],
    );
  }
}