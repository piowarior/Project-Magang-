import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/marketplace_model.dart';
import '../repositories/marketplace_repository.dart';

class CreateItemView extends ConsumerStatefulWidget {
  final List<MarketplaceCategoryModel> categories;
  const CreateItemView({Key? key, required this.categories}) : super(key: key);

  @override
  ConsumerState<CreateItemView> createState() => _CreateItemViewState();
}

class _CreateItemViewState extends ConsumerState<CreateItemView> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  int? _selectedCategoryId;
  File? _image;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.categories.isNotEmpty) _selectedCategoryId = widget.categories.first.id;
  }

  @override
  void dispose() {
    _titleCtrl.dispose(); _descCtrl.dispose(); _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  void _submit() async {
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(marketplaceRepositoryProvider).createItem(
        categoryId: _selectedCategoryId!,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.tryParse(_priceCtrl.text.trim()) ?? 0,
        image: _image,
      );
      if (mounted) { Navigator.pop(context, true); }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', '')), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jual Barang')),
      body: _isLoading
          ? const LoadingIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // Image picker
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3), style: BorderStyle.solid),
                      ),
                      child: _image != null
                          ? ClipRRect(borderRadius: BorderRadius.circular(12),
                              child: Image.file(_image!, fit: BoxFit.cover))
                          : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(Icons.add_photo_alternate_outlined, size: 48, color: AppColors.primary),
                              SizedBox(height: 8),
                              Text('Tambah Foto Barang', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                            ]),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Category
                  const Text('Kategori', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _selectedCategoryId,
                    items: widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                    onChanged: (v) => setState(() => _selectedCategoryId = v),
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                    validator: (v) => v == null ? 'Pilih kategori' : null,
                  ),
                  const SizedBox(height: 20),

                  CustomTextField(label: 'Nama Barang', hint: 'Contoh: Laptop Asus ROG', controller: _titleCtrl,
                      prefixIcon: Icons.inventory_2_outlined,
                      validator: (v) => v == null || v.isEmpty ? 'Nama tidak boleh kosong' : null),
                  const SizedBox(height: 20),

                  CustomTextField(label: 'Harga (Rp)', hint: '150000', controller: _priceCtrl,
                      prefixIcon: Icons.price_change_outlined,
                      keyboardType: TextInputType.number,
                      validator: (v) => v == null || v.isEmpty ? 'Harga tidak boleh kosong' : null),
                  const SizedBox(height: 20),

                  const Text('Deskripsi Barang', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descCtrl, maxLines: 5,
                    validator: (v) => v == null || v.isEmpty ? 'Deskripsi tidak boleh kosong' : null,
                    decoration: const InputDecoration(hintText: 'Kondisi, kelengkapan, alasan jual...'),
                  ),
                  const SizedBox(height: 36),
                  CustomButton(text: 'Iklankan Sekarang', onPressed: _submit, icon: Icons.sell_rounded),
                ]),
              ),
            ),
    );
  }
}
