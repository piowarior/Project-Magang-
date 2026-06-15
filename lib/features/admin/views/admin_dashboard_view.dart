import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';

class AdminDashboardView extends ConsumerStatefulWidget {
  const AdminDashboardView({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends ConsumerState<AdminDashboardView> {
  Map<String, dynamic>? _stats;
  List<dynamic> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final dio = ref.read(dioProvider);
      final statsResp = await dio.get(ApiEndpoints.adminStats);
      final usersResp = await dio.get(ApiEndpoints.adminUsers);
      setState(() {
        _stats = statsResp.data['data'];
        _users = usersResp.data['data'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteUser(int userId, String name) async {
    final confirm = await showDialog<bool>(context: context,
        builder: (_) => AlertDialog(
          title: const Text('Hapus User?'),
          content: Text('Akun "$name" akan dihapus permanen.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            TextButton(onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus', style: TextStyle(color: AppColors.error))),
          ],
        ));
    if (confirm == true) {
      try {
        final dio = ref.read(dioProvider);
        await dio.delete(ApiEndpoints.adminDeleteUser(userId));
        _load();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User berhasil dihapus'), backgroundColor: AppColors.success));
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Admin')),
      body: _isLoading
          ? const LoadingIndicator()
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  // Stats Grid
                  if (_stats != null) ...[
                    Text('Statistik Platform', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2, shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12, mainAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: [
                        _statCard('Total Mahasiswa', '${_stats!['total_users']}',
                            Icons.people_rounded, AppColors.primary, isDark),
                        _statCard('Total Postingan', '${_stats!['total_posts']}',
                            Icons.article_rounded, AppColors.secondary, isDark),
                        _statCard('Topik Diskusi', '${_stats!['total_forum_topics']}',
                            Icons.forum_rounded, AppColors.accent, isDark),
                        _statCard('Iklan Marketplace', '${_stats!['total_marketplace_items']}',
                            Icons.shopping_bag_rounded, Colors.purple, isDark),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  // User Management
                  Text('Manajemen User', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ..._users.map((u) {
                    final isAdmin = u['role'] == 'admin';
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isAdmin ? AppColors.accent.withOpacity(0.15) : AppColors.primary.withOpacity(0.1),
                          child: Text(
                            (u['name'] as String).isNotEmpty ? (u['name'] as String)[0].toUpperCase() : '?',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isAdmin ? AppColors.accent : AppColors.primary,
                            ),
                          ),
                        ),
                        title: Text(u['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        subtitle: Text('${u['nim'] ?? ''} • ${u['jurusan'] ?? ''}',
                            style: const TextStyle(fontSize: 12)),
                        trailing: isAdmin
                            ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text('Admin', style: TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.bold)),
                              )
                            : IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                onPressed: () => _deleteUser(u['id'], u['name'] ?? ''),
                              ),
                      ),
                    );
                  }).toList(),
                ]),
              ),
            ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Icon(icon, color: color, size: 28),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: color)),
          Text(label, style: TextStyle(fontSize: 12, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
        ]),
      ]),
    );
  }
}
