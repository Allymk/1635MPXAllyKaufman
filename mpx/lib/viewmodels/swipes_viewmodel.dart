import '../models/movie.dart';
import 'load_status.dart';

import 'package:flutter/foundation.dart';

/// everything the user has swiped
class SwipesState {
  const SwipesState({
    this.status = LoadStatus.loaded,
    this.liked = const [],
    this.disliked = const [],
    this.canUndo = false,
  });

  final LoadStatus status;
  final List<Movie> liked;
  final List<Movie> disliked;
  final bool canUndo;

  bool hasSeen(int id) =>
      liked.any((m) => m.id == id) || disliked.any((m) => m.id == id);
  bool isLiked(int id) => liked.any((m) => m.id == id);
  bool isDisliked(int id) => disliked.any((m) => m.id == id);
}

class SwipesViewModel extends ChangeNotifier {
  SwipesState _state = const SwipesState();
  SwipesState get state => _state;

  /// session history for undo, movie, wasLiked
  final List<(Movie, bool)> _history = [];

  bool hasSeen(int id) => _state.hasSeen(id);

  void like(Movie movie) => _record(movie, liked: true);
  void dislike(Movie movie) => _record(movie, liked: false);

  void _record(Movie movie, {required bool liked}) {
    _history.add((movie, liked));
    final liked0 = _state.liked.where((m) => m.id != movie.id).toList();
    final disliked0 = _state.disliked.where((m) => m.id != movie.id).toList();
    (liked ? liked0 : disliked0).insert(0, movie);
    _commit(liked0, disliked0);
  }

  /// reverts most recent swipe and puts last movie on top
  Movie? undoLast() {
    if (_history.isEmpty) return null;
    final (movie, _) = _history.removeLast();
    _commit(
      _state.liked.where((m) => m.id != movie.id).toList(),
      _state.disliked.where((m) => m.id != movie.id).toList(),
    );
    return movie;
  }

  void remove(int id) => _commit(
    _state.liked.where((m) => m.id != id).toList(),
    _state.disliked.where((m) => m.id != id).toList(),
  );

  /// used by undo after removing from the library
  void restore(Movie movie, {required bool liked, int index = 0}) {
    final l = _state.liked.where((m) => m.id != movie.id).toList();
    final d = _state.disliked.where((m) => m.id != movie.id).toList();
    final target = liked ? l : d;
    target.insert(
      index < 0 ? 0 : (index > target.length ? target.length : index),
      movie,
    );
    _commit(l, d);
  }

  void _commit(List<Movie> liked, List<Movie> disliked) {
    _state = SwipesState(
      liked: List.unmodifiable(liked),
      disliked: List.unmodifiable(disliked),
      canUndo: _history.isNotEmpty,
    );
    notifyListeners();
  }
}
