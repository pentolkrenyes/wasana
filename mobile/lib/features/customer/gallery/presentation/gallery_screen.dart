import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/wasana_widgets.dart';
import '../../../../shared/models/gallery_item_model.dart';
import '../../home/presentation/public_content_providers.dart';

/// Layar Galeri dokumentasi WASANA dengan filter kategori, pagination, & lightbox.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  String _friendlyError(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    return 'Gagal memuat galeri. Silakan coba lagi.';
  }

  void _openLightbox(BuildContext context, GalleryItemModel item) {
    final hasImage =
        !item.isPlaceholder &&
        item.imageUrl != null &&
        item.imageUrl!.trim().isNotEmpty;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: WasanaColors.whiteSurface,
        shape: RoundedRectangleBorder(borderRadius: WasanaRadii.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: 240,
                child: hasImage
                    ? Image.network(
                        item.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const _PlaceholderMedia(
                          note: 'Gambar gagal dimuat dari server.',
                        ),
                      )
                    : _PlaceholderMedia(
                        note:
                            item.placeholderNote ??
                            'Placeholder aset resmi WASANA.',
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(WasanaSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (item.category != null &&
                        item.category!.trim().isNotEmpty) ...<Widget>[
                      Text(
                        item.isPlaceholder
                            ? '${item.category!} • Placeholder'
                            : item.category!,
                        style: Theme.of(dialogContext).textTheme.labelSmall
                            ?.copyWith(
                              color: WasanaColors.champagneGold,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      item.title,
                      style: Theme.of(dialogContext).textTheme.titleMedium,
                    ),
                    if (item.description != null &&
                        item.description!.trim().isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        item.description!,
                        style: Theme.of(dialogContext).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: WasanaSpacing.md),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlineButton(
                        label: 'Tutup',
                        fullWidth: false,
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final galleryAsync = ref.watch(galleryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Galeri WASANA')),
      body: SafeArea(
        child: RefreshIndicator(
          color: WasanaColors.champagneGold,
          onRefresh: () => ref.read(galleryProvider.notifier).refresh(),
          child: galleryAsync.when(
            loading: () => const LoadingWidget(message: 'Memuat galeri...'),
            error: (error, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                SizedBox(
                  height: 440,
                  child: ErrorState(
                    message: _friendlyError(error),
                    onRetry: () => ref.read(galleryProvider.notifier).refresh(),
                  ),
                ),
              ],
            ),
            data: (state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (state.categories.isNotEmpty)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(
                        WasanaSpacing.md,
                        WasanaSpacing.sm,
                        WasanaSpacing.md,
                        WasanaSpacing.xs,
                      ),
                      child: Row(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(
                              right: WasanaSpacing.xs,
                            ),
                            child: ChoiceChip(
                              label: const Text('Semua'),
                              selected: state.selectedCategory == null,
                              onSelected: (_) => ref
                                  .read(galleryProvider.notifier)
                                  .selectCategory(null),
                            ),
                          ),
                          ...state.categories.map(
                            (category) => Padding(
                              padding: const EdgeInsets.only(
                                right: WasanaSpacing.xs,
                              ),
                              child: ChoiceChip(
                                label: Text(category),
                                selected: state.selectedCategory == category,
                                onSelected: (_) => ref
                                    .read(galleryProvider.notifier)
                                    .selectCategory(category),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: state.items.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: <Widget>[
                              SizedBox(
                                height: 380,
                                child: EmptyState(
                                  icon: Icons.photo_library_outlined,
                                  title: 'Belum Ada Foto Galeri',
                                  message: 'Dokumentasi untuk kategori ini belum tersedia.',
                                  actionLabel: state.selectedCategory != null
                                      ? 'Tampilkan Semua'
                                      : null,
                                  onAction: state.selectedCategory != null
                                      ? () => ref
                                            .read(galleryProvider.notifier)
                                            .selectCategory(null)
                                      : null,
                                ),
                              ),
                            ],
                          )
                        : LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = constraints.maxWidth >= 600
                                  ? 3
                                  : 2;
                              return CustomScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                slivers: <Widget>[
                                  SliverPadding(
                                    padding: const EdgeInsets.all(
                                      WasanaSpacing.md,
                                    ),
                                    sliver: SliverGrid(
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: columns,
                                            mainAxisSpacing: WasanaSpacing.sm,
                                            crossAxisSpacing: WasanaSpacing.sm,
                                            childAspectRatio: 0.78,
                                          ),
                                      delegate: SliverChildBuilderDelegate((
                                        context,
                                        index,
                                      ) {
                                        final item = state.items[index];
                                        return _GalleryGridCard(
                                          item: item,
                                          onTap: () =>
                                              _openLightbox(context, item),
                                        );
                                      }, childCount: state.items.length),
                                    ),
                                  ),
                                  if (state.hasMore)
                                    SliverToBoxAdapter(
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          WasanaSpacing.md,
                                          0,
                                          WasanaSpacing.md,
                                          WasanaSpacing.lg,
                                        ),
                                        child: Column(
                                          children: <Widget>[
                                            if (state.loadMoreError != null)
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: WasanaSpacing.xs,
                                                ),
                                                child: Text(
                                                  state.loadMoreError!,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color:
                                                            WasanaColors.error,
                                                      ),
                                                ),
                                              ),
                                            OutlineButton(
                                              label: 'Muat Lebih Banyak',
                                              isLoading: state.isLoadingMore,
                                              onPressed: () => ref
                                                  .read(
                                                    galleryProvider.notifier,
                                                  )
                                                  .loadMore(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GalleryGridCard extends StatelessWidget {
  const _GalleryGridCard({required this.item, required this.onTap});

  final GalleryItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasImage =
        !item.isPlaceholder &&
        item.imageUrl != null &&
        item.imageUrl!.trim().isNotEmpty;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: hasImage
                ? Image.network(
                    item.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const _PlaceholderMedia(note: 'Placeholder'),
                  )
                : const _PlaceholderMedia(note: 'Placeholder Aset Resmi'),
          ),
          Padding(
            padding: const EdgeInsets.all(WasanaSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                if (item.category != null &&
                    item.category!.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    item.isPlaceholder
                        ? '${item.category!} (Placeholder)'
                        : item.category!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderMedia extends StatelessWidget {
  const _PlaceholderMedia({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: WasanaColors.darkBrown),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(WasanaSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.photo_library_outlined,
                size: 28,
                color: WasanaColors.champagneGold,
              ),
              const SizedBox(height: 6),
              Text(
                note,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: WasanaColors.champagneGoldLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
