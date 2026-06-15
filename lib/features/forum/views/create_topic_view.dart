import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/forum_model.dart';
import '../providers/forum_provider.dart';

class CreateTopicView extends ConsumerStatefulWidget {
  final List<ForumCategoryModel> categories;

  const CreateTopicView({Key? key, required this.categories}) : super(key: key);

  @override
  ConsumerState<CreateTopicView> createState() => _CreateTopicViewState();
}

class _CreateTopicViewState extends ConsumerState<CreateTopicView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  int? _selectedCategoryId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.categories.isNotEmpty) {
      _selectedCategoryId = widget.categories.first.id;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate() || _selectedCategoryId == null) return;

    setState(() => _isLoading = true);

    final success = await ref.read(forumProvider.notifier).createTopic(
          categoryId: _selectedCategoryId!,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
        );

    setState(() => _isLoading = false);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Topik diskusi berhasil diterbitkan!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal membuat topik diskusi. Silakan coba lagi.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Diskusi Baru'),
      ),
      body: _isLoading
          ? const LoadingIndicator()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Choose Category Dropdown
                    const Text(
                      'Pilih Kategori Forum',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _selectedCategoryId,
                      onChanged: (value) {
                        setState(() {
                          _selectedCategoryId = value;
                        });
                      },
                      items: widget.categories
                          .map((cat) => DropdownMenuItem<int>(
                                value: cat.id,
                                child: Text(cat.name),
                              ))
                          .toList(),
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      validator: (value) => value == null ? 'Kategori harus dipilih' : null,
                    ),
                    const SizedBox(height: 24),

                    // Title Input
                    CustomTextField(
                      label: 'Judul Diskusi',
                      hint: 'Ketik judul utama diskusi Anda',
                      controller: _titleController,
                      prefixIcon: Icons.title_rounded,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Judul tidak boleh kosong';
                        }
                        if (value.length < 5) {
                          return 'Judul terlalu pendek (minimal 5 karakter)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Content Body Input
                    const Text(
                      'Isi Pembahasan Diskusi',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _contentController,
                      maxLines: 10,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Isi pembahasan tidak boleh kosong';
                        }
                        return null;
                      },
                      style: TextStyle(
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Tulis detail pertanyaan, ide, atau pengumuman diskusi Anda di sini...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Submit Button
                    CustomButton(
                      text: 'Terbitkan Diskusi',
                      onPressed: _submit,
                      icon: Icons.publish_rounded,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
