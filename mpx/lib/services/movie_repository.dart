import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/movie.dart';

class ApiConfig {
  static const String apiKey = String.fromEnvironment(
    'TMDB_API_KEY',
    defaultValue: '93e193809790aa9bd562d5fe5b0b4a74',
  );
  static const String host = 'api.themoviedb.org';
}

enum MovieErrorType { network, server, parse, missingKey }

class MovieApiException implements Exception {
  const MovieApiException(this.type, [this.detail]);
  final MovieErrorType type;
  final String? detail;
  @override
  String toString() => 'MovieApiException($type, $detail)';
}

/// What the ViewModels depend on
abstract class MovieRepository {
  Future<List<Genre>> fetchGenres();
  Future<MoviePage> fetchMovies({int? genreId, required int page});
}

class TmdbRepository implements MovieRepository {
  TmdbRepository({http.Client? client, String apiKey = ApiConfig.apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey;

  final http.Client _client;
  final String _apiKey;

  Future<String> _get(String path, Map<String, String> query) async {
    if (_apiKey.isEmpty) {
      throw const MovieApiException(MovieErrorType.missingKey);
    }
    final uri = Uri.https(ApiConfig.host, '/3/$path', {
      'api_key': _apiKey,
      'language': 'en-US',
      ...query,
    });
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 15));
    } catch (e) {
      throw MovieApiException(MovieErrorType.network, e.toString());
    }
    if (response.statusCode == 401) {
      throw const MovieApiException(MovieErrorType.missingKey);
    }
    if (response.statusCode != 200) {
      throw MovieApiException(
        MovieErrorType.server,
        'HTTP ${response.statusCode}',
      );
    }
    return response.body;
  }

  /// JSON decoding happens on a background isolate to keep the UI smooth.
  Future<T> _parse<T>(T Function(String) parser, String body) async {
    try {
      return await compute(parser, body);
    } catch (e) {
      throw MovieApiException(MovieErrorType.parse, e.toString());
    }
  }

  @override
  Future<List<Genre>> fetchGenres() async =>
      _parse(parseGenres, await _get('genre/movie/list', {}));

  @override
  Future<MoviePage> fetchMovies({int? genreId, required int page}) async =>
      _parse(
        parseMoviePage,
        await _get('discover/movie', {
          'page': '$page',
          'sort_by': 'popularity.desc',
          'include_adult': 'false',
          'vote_count.gte': '200',
          if (genreId != null) 'with_genres': '$genreId',
        }),
      );
}
