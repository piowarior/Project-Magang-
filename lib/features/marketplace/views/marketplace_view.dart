import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/marketplace_model.dart';
import '../repositories/marketplace_repository.dart';
import 'create_item_view.dart';

class MarketplaceView extends ConsumerStatefulWidget {
  const MarketplaceView({Key? key}) : super(key: key);

  @override
  ConsumerState<MarketplaceView> createState() => _MarketplaceViewState();
}

class _MarketplaceViewState extends ConsumerState<MarketplaceView> {
  List<MarketplaceCategoryModel> _categories = [];
  List<MarketplaceItemModel> _items = [];
  int? _selectedCategoryId;
  bool _isLoading = true;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isMoreLoading = false;
  final ScrollController _scrollController = ScrollController();
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _init();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadMoreItems();
    }
  }

  Future<void> _init() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final cats = await ref.read(marketplaceRepositoryProvider).fetchCategories();
      setState(() { _categories = cats; });
      await _fetchItems(refresh: true);
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _isLoading = false; });
    }
  }

  Future<void> _fetchItems({bool refresh = false}) async {
    if (refresh) setState(() { _currentPage = 1; _hasMore = true; _isLoading = true; });
    try {
      final result = await ref.read(marketplaceRepositoryProvider).fetchItems(
        _currentPage, categoryId: _selectedCategoryId);
      final newItems = result['items'] as List<MarketplaceItemModel>;
      setState(() {
        _items = refresh ? newItems : [..._items, ...newItems];
        _currentPage = result['current_page'] + 1;
        _hasMore = result['current_page'] < result['last_page'];
        _isLoading = false;
        _isMoreLoading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _isLoading = false; _isMoreLoading = false; });
    }
  }

  Future<void> _loadMoreItems() async {
    if (_isMoreLoading || !_hasMore) return;
    setState(() => _isMoreLoading = true);
    await _fetchItems();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentUser = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Marketplace Kampus')),
      body: Column(
        children: [
          // Category Filter
          if (_categories.isNotEmpty)
            SizedBox(
              height: 54,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: _categories.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    final isAll = _selectedCategoryId == null;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('Semua', style: TextStyle(
                          color: isAll ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight: FontWeight.bold,
                        )),
                        selected: isAll,
                        selectedColor: AppColors.primary,
                        backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                        onSelected: (_) { setState(() => _selectedCategoryId = null); _fetchItems(refresh: true); },
                      ),
                    );
                  }
                  final cat = _categories[index - 1];
                  final isSelected = _selectedCategoryId == cat.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat.name, style: TextStyle(
                        color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                        fontWeight: FontWeight.bold,
                      )),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                      onSelected: (_) { setState(() => _selectedCategoryId = cat.id); _fetchItems(refresh: true); },
                    ),
                  );
                },
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator()
                : _error != null
                    ? ErrorStateWidget(message: _error!, onRetry: _init)
                    : RefreshIndicator(
                        onRefresh: () => _fetchItems(refresh: true),
                        color: AppColors.primary,
                        child: _items.isEmpty
                            ? ListView(children: const [SizedBox(height: 120),
                                Center(child: Text('Belum ada barang.', style: TextStyle(color: Colors.grey)))])
                            : GridView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(16),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.72,
                                ),
                                itemCount: _items.length + (_hasMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index == _items.length) {
                                    return const Center(child: LoadingIndicator(size: 30));
                                  }
                                  final item = _items[index];
                                  final isOwner = currentUser?.id == item.userId;
                                  String? imageUrl;
                                  if (item.imagePath != null) {
                                    imageUrl = item.imagePath!.startsWith('http')
                                        ? item.imagePath : '${ApiEndpoints.storageUrl}${item.imagePath}';
                                  }
                                  return Card(
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () {},
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Image
                                          Expanded(
                                            child: imageUrl != null
                                                ? CachedNetworkImage(
                                                    imageUrl: imageUrl,
                                                    fit: BoxFit.cover,
                                                    width: double.infinity,
                                                    placeholder: (c, u) => Container(
                                                      color: isDark ? AppColors.borderDark : Colors.grey.shade100,
                                                      child: const Center(child: LoadingIndicator(size: 24)),
                                                    ),
                                                    errorWidget: (c, u, e) => Container(
                                                      color: isDark ? AppColors.borderDark : Colors.grey.shade100,
                                                      child: const Icon(Icons.shopping_bag_outlined, color: Colors.grey),
                                                    ),
                                                  )
                                                : Container(
                                                    color: isDark ? AppColors.borderDark : Colors.grey.shade100,
                                                    child: const Center(child: Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 40)),
                                                  ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(10),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                                const SizedBox(height: 4),
                                                Text(currencyFormat.format(item.price),
                                                    style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w800, fontSize: 14)),
                                                const SizedBox(height: 4),
                                                Row(children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                    decoration: BoxDecoration(
                                                      color: item.isAvailable ? AppColors.success.withOpacity(0.1) : AppColors.error.withOpacity(0.1),
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: Text(item.isAvailable ? 'Tersedia' : 'Terjual',
                                                        style: TextStyle(
                                                          fontSize: 10, fontWeight: FontWeight.bold,
                                                          color: item.isAvailable ? AppColors.success : AppColors.error,
                                                        )),
                                                  ),
                                                  if (isOwner) ...[
                                                    const Spacer(),
                                                    GestureDetector(
                                                      onTap: () async {
                                                        final ok = await showDialog<bool>(context: context,
                                                            builder: (_) => AlertDialog(
                                                              title: const Text('Hapus Barang?'),
                                                              content: const Text('Iklan barang ini akan dihapus permanen.'),
                                                              actions: [
                                                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                                                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus', style: TextStyle(color: AppColors.error))),
                                                              ],
                                                            ));
                                                        if (ok == true) {
                                                          try {
                                                            await ref.read(marketplaceRepositoryProvider).deleteItem(item.id);
                                                            _fetchItems(refresh: true);
                                                          } catch (_) {}
                                                        }
                                                      },
                                                      child: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                                    ),
                                                  ],
                                                ]),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.push<bool>(context,
              MaterialPageRoute(builder: (_) => CreateItemView(categories: _categories)));
          if (created == true) _fetchItems(refresh: true);
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_shopping_cart_rounded),
      ),
    );
  }
}
