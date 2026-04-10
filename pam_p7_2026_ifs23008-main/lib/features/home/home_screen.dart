// lib/features/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/route_constants.dart';
import '../../shared/widgets/top_app_bar_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopAppBarWidget(title: 'Home'),
      body: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  static const _menuItems = [
    _MenuItem(
      emoji: '🐄',
      label: 'Sapi',
      subtitle: 'Ternak sapi potong & perah',
    ),
    _MenuItem(
      emoji: '🐐',
      label: 'Kambing',
      subtitle: 'Ternak kambing & domba',
    ),
    _MenuItem(
      emoji: '🐖',
      label: 'Babi',
      subtitle: 'Ternak babi berkualitas',
    ),
    _MenuItem(
      emoji: '🐔',
      label: 'Ayam',
      subtitle: 'Ayam potong & petelur',
    ),
  ];

  static const _statItems = [
    _StatItem(emoji: '🌾', label: 'Pakan', value: 'Berkualitas'),
    _StatItem(emoji: '💉', label: 'Kesehatan', value: 'Terjaga'),
    _StatItem(emoji: '📦', label: 'Produksi', value: 'Optimal'),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Hero Banner ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withValues(alpha: 0.75),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Delcom Farm',
                        style: textTheme.headlineMedium?.copyWith(
                          color: colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Kelola peternakan Anda\ndengan mudah & modern',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onPrimary.withValues(alpha: 0.85),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: () => context.go(RouteConstants.farms),
                        style: FilledButton.styleFrom(
                          backgroundColor:
                          colorScheme.onPrimary.withValues(alpha: 0.2),
                          foregroundColor: colorScheme.onPrimary,
                        ),
                        child: const Text('Lihat Farm →'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text('🐄', style: textTheme.displayMedium),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Statistik Singkat ──
          Row(
            children: _statItems
                .map((s) => Expanded(child: _StatCard(item: s)))
                .toList()
                .expand((w) => [w, const SizedBox(width: 10)])
                .toList()
              ..removeLast(),
          ),

          const SizedBox(height: 24),

          // ── Jenis Ternak ──
          Text(
            'Jenis Ternak',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: _menuItems
                .map((item) => _MenuCard(item: item))
                .toList(),
          ),

          const SizedBox(height: 24),

          // ── Tips Peternakan ──
          Text(
            'Tips Hari Ini',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const _TipsCard(
            icon: Icons.tips_and_updates_outlined,
            tip:
            'Pastikan hewan ternak mendapat air bersih yang cukup setiap hari '
                'untuk menjaga kesehatan dan produktivitas.',
          ),
        ],
      ),
    );
  }
}

// ── Data classes ──

class _MenuItem {
  const _MenuItem({
    required this.emoji,
    required this.label,
    required this.subtitle,
  });
  final String emoji;
  final String label;
  final String subtitle;
}

class _StatItem {
  const _StatItem({
    required this.emoji,
    required this.label,
    required this.value,
  });
  final String emoji;
  final String label;
  final String value;
}

// ── Widget components ──

class _StatCard extends StatelessWidget {
  const _StatCard({required this.item});
  final _StatItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      color: colorScheme.primaryContainer.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(item.emoji,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              item.value,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              item.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.item});
  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 3,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context.go(RouteConstants.farms),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Text(item.emoji,
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.label,
                      style:
                      Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style:
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipsCard extends StatelessWidget {
  const _TipsCard({required this.icon, required this.tip});
  final IconData icon;
  final String tip;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colorScheme.secondary, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                tip,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
