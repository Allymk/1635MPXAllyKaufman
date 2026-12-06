import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../viewmodels/discover_viewmodel.dart';
import '../viewmodels/swipes_viewmodel.dart';
import '../widgets/movie_card.dart';
import '../widgets/state_views.dart';

/// full-screen info for a movie from the library, lets the user move it from liked to dislike
class MovieDetailScreen extends StatelessWidget {
  const MovieDetailScreen({super.key, required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final swipes = context.watch<SwipesViewModel>();
    final genres = context.watch<DiscoverViewModel>().state.genreNames(movie);
    final isLiked = swipes.state.isLiked(movie.id);
    final isDisliked = swipes.state.isDisliked(movie.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: AspectRatio(
                      aspectRatio: 2 / 3,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: PosterImage(url: movie.posterUrl('w500')),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(movie.title, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (movie.year != null)
                      Text(movie.year!, style: theme.textTheme.titleMedium),
                    RatingChip(rating: movie.voteAverage),
                  ],
                ),
                if (genres.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    genres,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text('Overview', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  movie.overview.isEmpty
                      ? 'No overview is available for this movie.'
                      : movie.overview,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (!isLiked)
                      FilledButton.icon(
                        onPressed: () => swipes.like(movie),
                        icon: const Icon(Icons.thumb_up_rounded),
                        label: const Text('Move to liked'),
                      ),
                    if (!isDisliked)
                      FilledButton.tonalIcon(
                        onPressed: () => swipes.dislike(movie),
                        icon: const Icon(Icons.thumb_down_rounded),
                        label: const Text('Move to disliked'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
