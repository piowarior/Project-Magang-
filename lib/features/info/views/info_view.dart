import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/widgets/custom_widgets.dart';
import '../models/announcement_model.dart';
import '../repositories/announcement_repository.dart';

class InfoView extends ConsumerStatefulWidget {
  const InfoView({Key? key}) : super(key: key);

  @override
  ConsumerState<InfoView> createState() => _InfoViewState();
}

class _InfoViewState extends ConsumerState<InfoView> {
  List<AnnouncementModel> _announcements = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final list = await ref.read(announcementRepositoryProvider).fetchAnnouncements();
      setState(() { _announcements = list; _isLoading = false; });
    } catch (e) {
      setState(() { _error = e.toString().replaceFirst('Exception: ', ''); _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Informasi Kampus')),
      body: _isLoading
          ? const LoadingIndicator()
          : _error != null
              ? ErrorStateWidget(message: _error!, onRetry: _loadAnnouncements)
              : RefreshIndicator(
                  onRefresh: _loadAnnouncements,
                  color: AppColors.primary,
                  child: _announcements.isEmpty
                      ? ListView(children: const [
                          SizedBox(height: 120),
                          Center(child: Text('Belum ada pengumuman.', style: TextStyle(color: Colors.grey))),
                        ])
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _announcements.length,
                          itemBuilder: (context, index) {
                            final item = _announcements[index];
                            final isEvent = item.type == 'event';
                            final dateStr = DateFormat('dd MMM yyyy', 'id').format(item.createdAt.toLocal());

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: isEvent
                                                ? AppColors.secondary.withOpacity(0.1)
                                                : AppColors.primary.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                isEvent ? Icons.event_rounded : Icons.campaign_rounded,
                                                size: 14,
                                                color: isEvent ? AppColors.secondary : AppColors.primary,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                isEvent ? 'Acara' : 'Pengumuman',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: isEvent ? AppColors.secondary : AppColors.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (item.isPinned) ...[
                                          const SizedBox(width: 8),
                                          const Icon(Icons.push_pin_rounded, size: 16, color: AppColors.accent),
                                        ],
                                        const Spacer(),
                                        Text(dateStr,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                            )),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(item.title,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, height: 1.3)),
                                    const SizedBox(height: 8),
                                    Text(item.content,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          height: 1.5,
                                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                        )),
                                    if (item.eventDate != null) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.secondary.withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.access_time_rounded, size: 16, color: AppColors.secondary),
                                            const SizedBox(width: 8),
                                            Text(
                                              DateFormat('EEEE, dd MMMM yyyy — HH:mm', 'id').format(item.eventDate!.toLocal()),
                                              style: const TextStyle(
                                                color: AppColors.secondary,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}
