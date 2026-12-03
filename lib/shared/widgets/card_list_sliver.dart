import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

import 'app_card.dart';
import 'async_view.dart';

/// The same card as [AppCard.flush] wrapping a [DividedColumn], but built a
/// row at a time.
///
/// The archive and the transaction list are the only screens long enough for
/// this to matter, and on those it matters a lot: a column builds and lays out
/// every child before the first frame, so opening a screen with a few hundred
/// stored rows paid for all of them at once. A sliver builds the rows that are
/// on screen and the rest as they are scrolled to.
///
/// The decoration is drawn once across the whole list — a per-row border would
/// double the hairlines and a per-row shadow would band — while the first and
/// last rows clip themselves, so an ink splash cannot square off the corners.
class CardListSliver extends StatelessWidget {
  const CardListSliver({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.margin = const EdgeInsets.symmetric(horizontal: Gap.screen),
    this.borderRadius = AppRadius.card,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final EdgeInsets margin;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.tokens;

    if (itemCount == 0) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverPadding(
      padding: margin,
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: borderRadius,
          border: Border.all(color: tokens.border),
          boxShadow: tokens.cardShadow,
        ),
        sliver: SliverList.builder(
          itemCount: itemCount,
          itemBuilder: (context, index) {
            final isFirst = index == 0;
            final isLast = index == itemCount - 1;

            Widget row = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isFirst)
                  Divider(height: 1, thickness: 1, color: tokens.border),
                itemBuilder(context, index),
              ],
            );

            if (isFirst || isLast) {
              row = ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: isFirst ? borderRadius.topLeft : Radius.zero,
                  topRight: isFirst ? borderRadius.topRight : Radius.zero,
                  bottomLeft: isLast ? borderRadius.bottomLeft : Radius.zero,
                  bottomRight: isLast ? borderRadius.bottomRight : Radius.zero,
                ),
                child: row,
              );
            }

            // The rows carry ink effects, which need a Material ancestor; the
            // card normally provides it.
            return Material(type: MaterialType.transparency, child: row);
          },
        ),
      ),
    );
  }
}

/// [AsyncView]'s treatment of loading and error states, as a sliver.
class SliverAsyncView<T> extends StatelessWidget {
  const SliverAsyncView({super.key, required this.value, required this.builder});

  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: builder,
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
      error: (error, stackTrace) => SliverToBoxAdapter(
        child: AsyncView<T>(
          value: AsyncValue<T>.error(error, stackTrace),
          builder: builder,
        ),
      ),
    );
  }
}
