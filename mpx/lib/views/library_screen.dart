import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../viewmodels/load_status.dart';
import '../viewmodels/swipes_viewmodel.dart';
import 'movie_detail_screen.dart';
import '../widgets/state_views.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static String _count(int n, String kind) =>
      n == 0 ? 'No $kind movies' : '$n $kind movie${n == 1 ? '' : 's'}';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SwipesViewModel>().state;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your library'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.thumb_up_rounded), text: 'Liked'),
              Tab(icon: Icon(Icons.thumb_down_rounded), text: 'Disliked'),
            ],
          ),
        ),
        body: state.status == LoadStatus.loading
            ? const LoadingView()
            : TabBarView(
                children: [
                  _MovieGrid(
                    movies: state.liked,
                    liked: true,
                    countLabel: _count(state.liked.length, 'liked'),
                    emptyIcon: Icons.thumb_up_outlined,
                    emptyTitle: 'No liked movies yet',
                    emptyBody:
                        'Swipe right on a movie and it will be saved here.',
                  ),
                  _MovieGrid(
                    movies: state.disliked,
                    liked: false,
                    countLabel: _count(state.disliked.length, 'disliked'),
                    emptyIcon: Icons.thumb_down_outlined,
                    emptyTitle: 'No disliked movies',
                    emptyBody: 'Movies you swipe left on are listed here.',
                  ),
                ],
              ),
      ),
    );
  }
}

class _MovieGrid extends StatelessWidget {
  const _MovieGrid({
    required this.movies,
    required this.liked,
    required this.countLabel,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyBody,
  });

  final List<Movie> movies;
  final bool liked;
  final String countLabel;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyBody;

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return EmptyView(icon: emptyIcon, title: emptyTitle, body: emptyBody);
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              countLabel,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 2 / 3,
            ),
            itemCount: movies.length,
            itemBuilder: (context, i) =>
                _MovieTile(movie: movies[i], liked: liked, index: i),
          ),
        ),
      ],
    );
  }
}

class _MovieTile extends StatelessWidget {
  const _MovieTile({
    required this.movie,
    required this.liked,
    required this.index,
  });

  final Movie movie;
  final bool liked;
  final int index;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<SwipesViewModel>();
    final scheme = Theme.of(context).colorScheme;

    // gesture: swipe a tile sideways to remove it
    return Dismissible(
      key: ValueKey('lib-${liked ? 'l' : 'd'}-${movie.id}'),
      background: _bg(scheme, Alignment.centerLeft),
      secondaryBackground: _bg(scheme, Alignment.centerRight),
      onDismissed: (_) {
        vm.remove(movie.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('${movie.title} removed'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => vm.restore(movie, liked: liked, index: index),
              ),
            ),
          );
      },
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => MovieDetailScreen(movie: movie),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PosterImage(url: movie.posterUrl('w342')),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xE6000000)],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 28, 10, 10),
                    child: Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bg(ColorScheme scheme, Alignment alignment) => Container(
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    decoration: BoxDecoration(
      color: scheme.errorContainer,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
  );
}
