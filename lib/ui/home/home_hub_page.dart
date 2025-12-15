import 'package:flutter/material.dart';
import 'dart:ui';

import '../../app_theme.dart';
import '../../core/models/detection_record.dart';
import '../../core/models/record_filter.dart';
import '../../core/services/detection_storage_service.dart';
import '../../core/services/jersey_classifier_service.dart';
import '../camera/camera_detection_page.dart';
import '../history/history_page.dart';
import '../analytics/dashboard_page.dart';
import '../detection/detection_result_page.dart';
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
          expandedHeight: 240,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryBlue.withOpacity(0.95),
                    AppColors.accentTeal.withOpacity(0.85),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                child: const Icon(
                                  Icons.pets_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Farm Animals Identifier',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                total == 0
                                    ? 'Start your first detection'
                                    : '$total total detections',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(25),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (_) => const ClassSelectionPage()),
                                  );
                                },
                                child: const Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.flash_on_rounded,
                                        color: AppColors.primaryIndigo,
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Start Detection',
                                        style: TextStyle(
                                          color: AppColors.primaryIndigo,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(25),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(25),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const ClassSelectionPage()),
                                    );
                                  },
                                  child: const Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.explore_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Explore',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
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
                      _EnhancedStatCard(
                        title: 'Today',
                        value: '${todayStats.detectionCount}',
                        subtitle: 'Detections',
                        icon: Icons.today_rounded,
                        color: AppColors.primaryBlue,
                        gradient: LinearGradient(
                          colors: [AppColors.primaryBlue, AppColors.primaryIndigo],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _EnhancedStatCard(
                        title: 'Accuracy',
                        value: '${(todayStats.accuracy * 100).toStringAsFixed(0)}%',
                        subtitle: 'Today',
                        icon: Icons.trending_up_rounded,
                        color: Colors.green,
                        gradient: LinearGradient(
                          colors: [Colors.green, Colors.teal],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _EnhancedStatCard(
                        title: 'Confidence',
                        value: '${(todayStats.avgConfidence * 100).toStringAsFixed(0)}%',
                        subtitle: 'Avg',
                        icon: Icons.speed_rounded,
                        color: AppColors.accentTeal,
                        gradient: LinearGradient(
                          colors: [AppColors.accentTeal, AppColors.primaryIndigo],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _EnhancedActionChipTile(
                        icon: Icons.flash_on_rounded,
                        label: 'Quick Detect',
                        color: AppColors.primaryBlue,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ClassSelectionPage()),
                          );
                        },
                      ),
                      const SizedBox(width: 10),
                      _EnhancedActionChipTile(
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
                      _EnhancedActionChipTile(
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
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Timeline',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const HistoryPage()),
                        );
                      },
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: const Text('View All'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryBlue,
                      ),
                    ),
                  ],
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

class _EnhancedStatCard extends StatelessWidget {
  const _EnhancedStatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.gradient,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _EnhancedActionChipTile extends StatelessWidget {
  const _EnhancedActionChipTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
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
    final isCorrect = record.isCorrect;
    final colorIndex = record.predictedIndex % AppColors.classColors.length;
    final accentColor = AppColors.classColors[colorIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DetectionResultPage(
                  detectedClassName: record.predictedClass,
                  confidence: record.confidence * 100,
                  scores: record.scores,
                  recordId: record.id,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/${JerseyClassifierService.instance.cleanLabel(record.predictedClass).toLowerCase()}.png',
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                      cacheWidth: 72,
                      cacheHeight: 72,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.pets_rounded,
                            color: accentColor,
                            size: 28,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        JerseyClassifierService.instance.cleanLabel(record.predictedClass),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${(record.confidence * 100).toStringAsFixed(1)}% confidence',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isCorrect ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    size: 16,
                    color: isCorrect ? Colors.green : Colors.red,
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
