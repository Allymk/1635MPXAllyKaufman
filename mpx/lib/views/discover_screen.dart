import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../viewmodels/discover_viewmodel.dart';
import '../viewmodels/load_status.dart';
import '../viewmodels/swipes_viewmodel.dart';
import '../widgets/flip_card.dart';
import '../widgets/movie_card.dart';
import '../widgets/state_views.dart';
import '../widgets/swipe_card.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  /// main discover screen of the app
  Future<void> _undo(BuildContext context) async {
    final discover = context.read<DiscoverViewModel>();
    final movie = await context.read<SwipesViewModel>().undoLast();
    if (movie != null) discover.putBack(movie);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DiscoverViewModel>();
    final canUndo = context.select<SwipesViewModel, bool>(
      (s) => s.state.canUndo,
    );
    final state = vm.state;

    Widget body;
    switch (state.status) {
      case LoadStatus.loading:
        body = const LoadingView();
      case LoadStatus.error:
        body = ErrorView(type: state.errorType, onRetry: vm.reload);
      case LoadStatus.loaded:
        body = state.isEmpty
            ? EmptyView(
                icon: Icons.theaters_rounded,
                title: "You've swiped through everything here",
                body: 'Pick another genre or reload to look again.',
                actionLabel: 'Reload movies',
                onAction: vm.reload,
              )
            : const _Deck();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find your next movie'),
        actions: [
          IconButton(
            tooltip: 'Undo last swipe',
            icon: const Icon(Icons.undo_rounded),
            onPressed: canUndo ? () => _undo(context) : null,
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: state.status == LoadStatus.loading ? null : vm.reload,
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.genres.isNotEmpty) const _GenreBar(),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _GenreBar extends StatelessWidget {
  const _GenreBar();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DiscoverViewModel>();
    final state = vm.state;
    final chips = <(int?, String)>[
      (null, 'All genres'),
      for (final g in state.genres) (g.id, g.name),
    ];
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) => ChoiceChip(
          label: Text(chips[i].$2),
          selected: chips[i].$1 == state.selectedGenreId,
          onSelected: (_) => vm.selectGenre(chips[i].$1),
        ),
      ),
    );
  }
}

class _Deck extends StatefulWidget {
  const _Deck();

  @override
  State<_Deck> createState() => _DeckState();
}

class _DeckState extends State<_Deck> {
  final SwipeController _swipe = SwipeController();
  final FlipController _flip = FlipController();

  void _onSwiped(SwipeDirection direction, Movie movie) {
    final swipes = context.read<SwipesViewModel>();
    if (direction == SwipeDirection.right) {
      swipes.like(movie);
      HapticFeedback.mediumImpact(); // vibration feedback
    } else {
      swipes.dislike(movie);
      HapticFeedback.lightImpact();
    }
    context.read<DiscoverViewModel>().dismissCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DiscoverViewModel>().state;
    final top = state.current;
    if (top == null) return const SizedBox.shrink();
    final next = state.next;
    final genres = state.genreNames(top);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 2 / 3,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (next != null)
                          Transform.scale(
                            scale: 0.94,
                            child: MovieCardFront(
                              key: ValueKey('behind-${next.id}'),
                              movie: next,
                              showTitle: false,
                            ),
                          ),
                        // animation: the next card scales + fades in.
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween(
                                    begin: 0.94,
                                    end: 1.0,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          // gesture: drag to swipe, tap to flip.
                          child: SwipeCard(
                            key: ValueKey(top.id),
                            controller: _swipe,
                            onSwiped: (d) => _onSwiped(d, top),
                            child: FlipCard(
                              controller: _flip,
                              front: MovieCardFront(movie: top),
                              back: MovieCardBack(movie: top, genres: genres),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    iconSize: 32,
                    tooltip: 'Dislike',
                    onPressed: () => _swipe.swipe(SwipeDirection.left),
                    icon: const Icon(Icons.thumb_down_rounded),
                  ),
                  const SizedBox(width: 24),
                  IconButton.outlined(
                    iconSize: 28,
                    tooltip: 'Show info',
                    onPressed: _flip.toggle,
                    icon: const Icon(Icons.info_outline_rounded),
                  ),
                  const SizedBox(width: 24),
                  IconButton.filled(
                    iconSize: 32,
                    tooltip: 'Like',
                    onPressed: () => _swipe.swipe(SwipeDirection.right),
                    icon: const Icon(Icons.thumb_up_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
