import 'package:flutter/material.dart';

import '../../services/movie_repository.dart';

///messages for different error states
String errorMessage(MovieErrorType? type) {
  switch (type) {
    case MovieErrorType.network:
      return "Can't reach the movie service. Check your connection and try again.";
    case MovieErrorType.server:
      return 'The movie service had a problem. Try again in a moment.';
    case MovieErrorType.missingKey:
      return 'The TMDB API key is missing or invalid. Run the app with --dart-define=TMDB_API_KEY=your_key.';
    case MovieErrorType.parse:
    case null:
      return 'Something went wrong loading movies. Try again.';
  }
}

/// loading spinner
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 72, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (body != null) ...[
                const SizedBox(height: 8),
                Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
              if (actionLabel != null) ...[
                const SizedBox(height: 24),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// error message widget with Try Again button
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.type, required this.onRetry});

  final MovieErrorType? type;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => _MessageView(
    icon: switch (type) {
      MovieErrorType.network => Icons.wifi_off_rounded,
      MovieErrorType.missingKey => Icons.vpn_key_off_rounded,
      _ => Icons.error_outline_rounded,
    },
    title: errorMessage(type),
    actionLabel: 'Try again',
    onAction: onRetry,
  );
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _MessageView(
    icon: icon,
    title: title,
    body: body,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

/// poster with loading, error and empty-url handling.
class PosterImage extends StatelessWidget {
  const PosterImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget placeholder([Widget? child]) => ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child:
            child ??
            Icon(
              Icons.movie_outlined,
              size: 48,
              color: scheme.onSurfaceVariant,
            ),
      ),
    );
    if (url.isEmpty) return placeholder();
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final total = progress.expectedTotalBytes;
        return placeholder(
          CircularProgressIndicator(
            value: total == null
                ? null
                : progress.cumulativeBytesLoaded / total,
          ),
        );
      },
      errorBuilder: (_, __, ___) => placeholder(),
    );
  }
}
