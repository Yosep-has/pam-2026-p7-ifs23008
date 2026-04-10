// lib/features/farm/farm_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/route_constants.dart';
import '../../data/models/farm_model.dart';
import '../../providers/farm_provider.dart';
import '../../shared/widgets/error_widget.dart';
import '../../shared/widgets/loading_widget.dart';
import '../../shared/widgets/top_app_bar_widget.dart';

class FarmScreen extends StatefulWidget {
  const FarmScreen({super.key});

  @override
  State<FarmScreen> createState() => _FarmScreenState();
}

class _FarmScreenState extends State<FarmScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FarmProvider>().loadFarms();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FarmProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: TopAppBarWidget(
            title: 'Farm',
            withSearch: true,
            searchQuery: provider.searchQuery,
            onSearchQueryChange: provider.updateSearchQuery,
          ),
          body: _buildBody(provider),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final added = await context.push<bool>(RouteConstants.farmsAdd);
              if (added == true && context.mounted) {
                provider.loadFarms();
              }
            },
            tooltip: 'Tambah Hewan Ternak',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _buildBody(FarmProvider provider) {
    return switch (provider.status) {
      FarmStatus.loading || FarmStatus.initial => const LoadingWidget(),
      FarmStatus.error => AppErrorWidget(
        message: provider.errorMessage,
        onRetry: () => provider.loadFarms(),
      ),
      FarmStatus.success => _FarmBody(
        farms: provider.farms,
        onOpen: (id) => context.go(RouteConstants.farmsDetail(id)),
      ),
    };
  }
}

class _FarmBody extends StatelessWidget {
  const _FarmBody({required this.farms, required this.onOpen});

  final List<FarmModel> farms;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    if (farms.isEmpty) {
      return Center(
        child: Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Tidak ada data hewan ternak!',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<FarmProvider>().loadFarms(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: farms.length,
        itemBuilder: (context, index) {
          return _FarmItemCard(
            farm: farms[index],
            onOpen: onOpen,
          );
        },
      ),
    );
  }
}

class _FarmItemCard extends StatelessWidget {
  const _FarmItemCard({required this.farm, required this.onOpen});

  final FarmModel farm;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 4,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onOpen(farm.id!),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Gambar hewan ternak
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  farm.gambar,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 70,
                    height: 70,
                    color: colorScheme.primaryContainer,
                    child: Icon(Icons.pets, color: colorScheme.primary),
                  ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return SizedBox(
                      width: 70,
                      height: 70,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                              : null,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Info nama, populasi
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farm.nama,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      farm.deskripsi,
                      style: Theme.of(context).textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.groups_outlined,
                            size: 14, color: colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Populasi: ${farm.jumlah}',
                          style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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
