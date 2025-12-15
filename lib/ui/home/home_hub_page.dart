import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../core/models/detection_record.dart';
import '../../core/models/record_filter.dart';
import '../../core/services/detection_storage_service.dart';
import '../../core/services/jersey_classifier_service.dart';
import '../camera/camera_detection_page.dart';
import '../history/history_page.dart';
import '../analytics/dashboard_page.dart';
import 'class_selection_page.dart';

class HomeHubPage extends StatelessWidget {
  const HomeHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = DetectionStorageService.instance;
    final total = storage.records.length;
    final todayStats = storage.getDailyStats(1, RecordFilter.all).first;
    final timeline = _groupByDate(storage.getRecentRecords(20));

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: Theme.of(context).cardColor,
          expandedHeight: 220,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryBlue.withOpacity(0.9),
                    AppColors.accentTeal.withOpacity(0.7),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jersey Identifier',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      total == 0
                          ? 'Start your first detection'
                          : '$total total detections',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primaryIndigo,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const CameraDetectionPage()),
                            );
                          },
                          icon: const Icon(Icons.flash_on_rounded),
                          label: const Text('Start Detection'),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const ClassSelectionPage()),
                            );
                          },
                          child: const Text('Explore Jerseys'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 110,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _StatCard(title: 'Today', value: '${todayStats.detectionCount}', subtitle: 'Detections'),
                      const SizedBox(width: 12),
                      _StatCard(title: 'Accuracy', value: '${(todayStats.accuracy * 100).toStringAsFixed(0)}%', subtitle: 'Today'),
                      const SizedBox(width: 12),
                      _StatCard(title: 'Confidence', value: '${(todayStats.avgConfidence * 100).toStringAsFixed(0)}%', subtitle: 'Avg'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _ActionChipTile(
                        icon: Icons.flash_on_rounded,
                        label: 'Quick Detect',
                        color: AppColors.primaryBlue,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const CameraDetectionPage()),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _ActionChipTile(
                        icon: Icons.category_rounded,
                        label: 'Select Class',
                        color: AppColors.primaryIndigo,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ClassSelectionPage()),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _ActionChipTile(
                        icon: Icons.history_rounded,
                        label: 'History',
                        color: AppColors.textSecondary,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const HistoryPage()),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _ActionChipTile(
                        icon: Icons.insights_rounded,
                        label: 'Analytics',
                        color: AppColors.accentTeal,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const DashboardPage()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Timeline',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
        ),
        for (final entry in timeline.entries)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatDayHeader(entry.key),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  ...entry.value.map((r) => _TimelineEntry(record: r)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.subtitle});
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const Spacer(),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class _ActionChipTile extends StatelessWidget {
  const _ActionChipTile({required this.icon, required this.label, required this.color, required this.onTap});
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3)),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.record});
  final DetectionRecord record;

  @override
  Widget build(BuildContext context) {
    final colorIndex = record.predictedIndex % AppColors.classColors.length;
    final cleanClassName = JerseyClassifierService.instance.cleanLabel(record.predictedClass).toLowerCase();
    final imagePath = 'assets/images/$cleanClassName.png';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.classColors[colorIndex],
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.classColors[colorIndex].withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.classColors[colorIndex].withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                imagePath,
                width: 36,
                height: 36,
                fit: BoxFit.contain,
                cacheWidth: 72,
                cacheHeight: 72,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) return child;
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    child: child,
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.classColors[colorIndex].withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.pets_rounded,
                      color: AppColors.classColors[colorIndex],
                      size: 28,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  JerseyClassifierService.instance.cleanLabel(record.predictedClass),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  '${(record.confidence * 100).toStringAsFixed(1)}% • ${_formatTimestamp(record.timestamp)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: (record.isCorrect ? Colors.green : Colors.red).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              record.isCorrect ? Icons.check_circle : Icons.cancel,
              color: record.isCorrect ? Colors.green : Colors.red,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

Map<DateTime, List<DetectionRecord>> _groupByDate(List<DetectionRecord> records) {
  final map = <DateTime, List<DetectionRecord>>{};
  for (final r in records) {
    final key = DateTime(r.timestamp.year, r.timestamp.month, r.timestamp.day);
    (map[key] ??= []).add(r);
  }
  final sortedKeys = map.keys.toList()..sort((a, b) => b.compareTo(a));
  final sorted = <DateTime, List<DetectionRecord>>{};
  for (final k in sortedKeys) {
    sorted[k] = map[k]!..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }
  return sorted;
}

String _formatTimestamp(DateTime timestamp) {
  final now = DateTime.now();
  final diff = now.difference(timestamp);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${timestamp.month}/${timestamp.day}/${timestamp.year}';
}

String _formatDayHeader(DateTime date) {
  final today = DateTime.now();
  final d = DateTime(date.year, date.month, date.day);
  final t = DateTime(today.year, today.month, today.day);
  if (d == t) return 'Today';
  if (t.subtract(const Duration(days: 1)) == d) return 'Yesterday';
  return '${date.month}/${date.day}/${date.year}';
}
