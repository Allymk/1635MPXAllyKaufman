import '../models/movie.dart';
import '../services/movie_repository.dart';
import 'load_status.dart';

import 'package:flutter/foundation.dart';

/// discover screen
class DiscoverState {
  const DiscoverState({
    this.status = LoadStatus.loading,
    this.genres = const [],
    this.selectedGenreId,
    this.deck = const [],
    this.page = 0,
    this.totalPages = 1,
    this.errorType,
  });

  final LoadStatus status;
  final List<Genre> genres;
  final int? selectedGenreId; // null = all genres
  final List<Movie> deck; // first = top card
  final int page;
  final int totalPages;
  final MovieErrorType? errorType;

  Movie? get current => deck.isEmpty ? null : deck.first;
  Movie? get next => deck.length > 1 ? deck[1] : null;
  bool get isEmpty => status == LoadStatus.loaded && deck.isEmpty;
  bool get hasMorePages => page < totalPages;

  String genreNames(Movie m) => genres
      .where((g) => m.genreIds.contains(g.id))
      .map((g) => g.name)
      .join(', ');

  DiscoverState copyWith({
    LoadStatus? status,
    List<Genre>? genres,
    int? selectedGenreId,
    bool clearGenre = false,
    List<Movie>? deck,
    int? page,
    int? totalPages,
    MovieErrorType? errorType,
    bool clearError = false,
  }) => DiscoverState(
    status: status ?? this.status,
    genres: genres ?? this.genres,
    selectedGenreId: clearGenre
        ? null
        : (selectedGenreId ?? this.selectedGenreId),
    deck: deck ?? this.deck,
    page: page ?? this.page,
    totalPages: totalPages ?? this.totalPages,
    errorType: clearError ? null : (errorType ?? this.errorType),
  );
}

class DiscoverViewModel extends ChangeNotifier {
  DiscoverViewModel(this._repository, {required bool Function(int id) isSeen})
    : _isSeen = isSeen;

  final MovieRepository _repository;
  final bool Function(int id) _isSeen;

  DiscoverState _state = const DiscoverState();
  DiscoverState get state => _state;

  int _requestId = 0; // drops stale responses
  bool _loadingMore = false;

  void _emit(DiscoverState s) {
    _state = s;
    notifyListeners();
  }

  MovieErrorType _typeOf(Object e) =>
      e is MovieApiException ? e.type : MovieErrorType.parse;

  /// load genres and the first page of the deck.
  Future<void> load() async {
    final id = ++_requestId;
    _emit(_state.copyWith(status: LoadStatus.loading, clearError: true));
    try {
      final genres = _state.genres.isEmpty
          ? await _repository.fetchGenres()
          : _state.genres;
      if (id != _requestId) return;
      await _fillDeck(id, existing: const [], startPage: 1, genres: genres);
    } catch (e) {
      if (id == _requestId) {
        _emit(_state.copyWith(status: LoadStatus.error, errorType: _typeOf(e)));
      }
    }
  }

  /// choose a genre filter (null = all)
  Future<void> selectGenre(int? genreId) async {
    if (genreId == _state.selectedGenreId &&
        _state.status == LoadStatus.loaded) {
      return;
    }
    final id = ++_requestId;
    _emit(
      _state.copyWith(
        status: LoadStatus.loading,
        selectedGenreId: genreId,
        clearGenre: genreId == null,
        deck: const [],
        clearError: true,
      ),
    );
    try {
      await _fillDeck(id, existing: const [], startPage: 1);
    } catch (e) {
      if (id == _requestId) {
        _emit(_state.copyWith(status: LoadStatus.error, errorType: _typeOf(e)));
      }
    }
  }

  /// refresh the current filter
  Future<void> reload() async {
    final id = ++_requestId;
    _emit(
      _state.copyWith(
        status: LoadStatus.loading,
        deck: const [],
        clearError: true,
      ),
    );
    try {
      final genres = _state.genres.isEmpty
          ? await _repository.fetchGenres()
          : _state.genres;
      if (id != _requestId) return;
      await _fillDeck(id, existing: const [], startPage: 1, genres: genres);
    } catch (e) {
      if (id == _requestId) {
        _emit(_state.copyWith(status: LoadStatus.error, errorType: _typeOf(e)));
      }
    }
  }

  /// gets pages until there are a few unseen movies or pages run out
  Future<void> _fillDeck(
    int id, {
    required List<Movie> existing,
    required int startPage,
    List<Genre>? genres,
  }) async {
    var page = startPage;
    var total = _state.totalPages;
    final collected = [...existing];
    var attempts = 0;
    do {
      final result = await _repository.fetchMovies(
        genreId: _state.selectedGenreId,
        page: page,
      );
      if (id != _requestId) return;
      total = result.totalPages;
      for (final m in result.movies) {
        if (!_isSeen(m.id) && !collected.any((c) => c.id == m.id)) {
          collected.add(m);
        }
      }
      page++;
      attempts++;
    } while (collected.length - existing.length < 5 &&
        page <= total &&
        attempts < 5);

    // merge with the deck, the user may have swiped while we fetched
    final fresh = collected
        .skip(existing.length)
        .where((m) => !_state.deck.any((d) => d.id == m.id));
    _emit(
      _state.copyWith(
        status: LoadStatus.loaded,
        genres: genres,
        deck: List.unmodifiable([..._state.deck, ...fresh]),
        page: page - 1,
        totalPages: total,
        clearError: true,
      ),
    );
  }

  /// loads more movies in the deck
  Future<void> _loadMore() async {
    if (_loadingMore || !_state.hasMorePages) return;
    _loadingMore = true;
    final id = _requestId;
    try {
      await _fillDeck(id, existing: _state.deck, startPage: _state.page + 1);
    } catch (_) {
      // ignore
    } finally {
      _loadingMore = false;
    }
  }

  /// Command: remove the top card after a swipe
  void dismissCurrent() {
    if (_state.deck.isEmpty) return;
    _emit(_state.copyWith(deck: List.unmodifiable(_state.deck.skip(1))));
    if (_state.deck.length <= 4) _loadMore();
  }

  /// put an un-swiped movie back on top - Undo
  void putBack(Movie movie) {
    _emit(
      _state.copyWith(
        status: LoadStatus.loaded,
        deck: List.unmodifiable([
          movie,
          ..._state.deck.where((m) => m.id != movie.id),
        ]),
      ),
    );
  }
}
