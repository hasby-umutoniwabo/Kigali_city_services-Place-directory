import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/listing_model.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../providers/listing_provider.dart';
import '../../utils/theme.dart';

class ListingFormScreen extends StatefulWidget {
  final ListingModel? listing;

  const ListingFormScreen({super.key, this.listing});

  @override
  State<ListingFormScreen> createState() => _ListingFormScreenState();
}

class _ListingFormScreenState extends State<ListingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  String _category = kCategories.first;

  bool get _isEditing => widget.listing != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final l = widget.listing!;
      _nameCtrl.text = l.name;
      _addressCtrl.text = l.address;
      _contactCtrl.text = l.contact;
      _descCtrl.text = l.description;
      _latCtrl.text = l.latitude.toString();
      _lngCtrl.text = l.longitude.toString();
      _category = l.category;
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _addressCtrl,
      _contactCtrl,
      _descCtrl,
      _latCtrl,
      _lngCtrl
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final uid = context.read<ap.AuthProvider>().firebaseUser!.uid;
    final provider = context.read<ListingProvider>();

    final listing = ListingModel(
      id: widget.listing?.id ?? '',
      name: _nameCtrl.text.trim(),
      category: _category,
      address: _addressCtrl.text.trim(),
      contact: _contactCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      latitude: double.parse(_latCtrl.text.trim()),
      longitude: double.parse(_lngCtrl.text.trim()),
      createdBy: uid,
      timestamp: widget.listing?.timestamp ?? DateTime.now(),
      rating: widget.listing?.rating ?? 0.0,
      reviewCount: widget.listing?.reviewCount ?? 0,
    );

    bool success;
    if (_isEditing) {
      success = await provider.updateListing(listing);
    } else {
      success = await provider.createListing(listing);
    }

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing
              ? 'Listing updated successfully'
              : 'Listing created successfully'),
          backgroundColor: kGold.withOpacity(0.8),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Listing' : 'New Listing'),
        leading: const BackButton(),
      ),
      body: Consumer<ListingProvider>(
        builder: (context, provider, _) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _Field(
                  controller: _nameCtrl,
                  label: 'Place / Service Name',
                  icon: Icons.store_outlined,
                  validator: (v) =>
                      v!.isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: kCardBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _category,
                      isExpanded: true,
                      dropdownColor: kCardBg,
                      style: const TextStyle(color: kTextLight),
                      icon: const Icon(Icons.keyboard_arrow_down,
                          color: kTextMuted),
                      items: kCategories
                          .map((c) =>
                              DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setState(() => _category = v!),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _addressCtrl,
                  label: 'Address',
                  icon: Icons.location_on_outlined,
                  validator: (v) =>
                      v!.isEmpty ? 'Address is required' : null,
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _contactCtrl,
                  label: 'Contact Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      v!.isEmpty ? 'Contact is required' : null,
                ),
                const SizedBox(height: 16),
                _Field(
                  controller: _descCtrl,
                  label: 'Description',
                  icon: Icons.description_outlined,
                  maxLines: 3,
                  validator: (v) =>
                      v!.isEmpty ? 'Description is required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        controller: _latCtrl,
                        label: 'Latitude',
                        icon: Icons.explore_outlined,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                                decimal: true, signed: true),
                        validator: (v) {
                          if (v!.isEmpty) return 'Required';
                          if (double.tryParse(v) == null) return 'Invalid';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _Field(
                        controller: _lngCtrl,
                        label: 'Longitude',
                        icon: Icons.explore_outlined,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                                decimal: true, signed: true),
                        validator: (v) {
                          if (v!.isEmpty) return 'Required';
                          if (double.tryParse(v) == null) return 'Invalid';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                if (provider.error != null) ...[
                  const SizedBox(height: 12),
                  Text(provider.error!,
                      style: const TextStyle(
                          color: Colors.redAccent, fontSize: 13)),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: provider.loading
                      ? const Center(
                          child:
                              CircularProgressIndicator(color: kGold))
                      : ElevatedButton(
                          onPressed: _submit,
                          child: Text(_isEditing
                              ? 'Save Changes'
                              : 'Add Listing'),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: kTextLight),
      validator: validator,
      decoration: InputDecoration(
        hintText: label,
        prefixIcon: Icon(icon, color: kTextMuted, size: 20),
      ),
    );
  }
}