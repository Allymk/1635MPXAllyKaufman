import 'dart:convert';

///Genre constructor
class Genre {
  const Genre({required this.id, required this.name});
  final int id;
  final String name;
}

/// Movie Construction
class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.releaseDate,
    required this.voteAverage,
    this.posterPath,
    this.backdropPath,
    this.genreIds = const [],
  });

  final int id;
  final String title;
  final String overview;
  final String releaseDate; // "2024-05-17"
  final double voteAverage; // rating
  final String? posterPath;
  final String? backdropPath;
  final List<int> genreIds;

  String? get year =>
      releaseDate.length >= 4 ? releaseDate.substring(0, 4) : null;

  /// TMDB poster
  String posterUrl([String size = 'w500']) =>
      posterPath == null ? '' : 'https://image.tmdb.org/t/p/$size$posterPath';

  /// Gets data from API and converts it into a Movie object
  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    id: json['id'] as int,
    title: ((json['title'] ?? json['name'] ?? '') as String),
    overview: (json['overview'] ?? '') as String,
    releaseDate: (json['release_date'] ?? '') as String,
    voteAverage: ((json['vote_average'] ?? 0) as num).toDouble(),
    posterPath: json['poster_path'] as String?,
    backdropPath: json['backdrop_path'] as String?,
    genreIds: List.unmodifiable(
      ((json['genre_ids'] ?? const []) as List).map((e) => e as int),
    ),
  );

  ///makes sure there are no duplicate movies
  @override
  bool operator ==(Object other) => other is Movie && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// One page of results from TMDB
class MoviePage {
  const MoviePage({
    required this.movies,
    required this.page,
    required this.totalPages,
  });
  final List<Movie> movies;

  ///list of movies on page
  final int page;

  ///page number
  final int totalPages;

  ///total pages of movies from TMDB
}

///Converts each movie from the list to a movie object
MoviePage parseMoviePage(String body) {
  final json = jsonDecode(body) as Map<String, dynamic>;
  final results = (json['results'] ?? const []) as List;
  final total = (json['total_pages'] ?? 1) as int;
  return MoviePage(
    movies: List.unmodifiable(
      results
          .map((e) => Movie.fromJson(e as Map<String, dynamic>))
          // Movie that doesn't have a poster gets dropped
          .where((m) => m.posterPath != null && m.title.isNotEmpty),
    ),
    page: (json['page'] ?? 1) as int,
    totalPages: total > 500 ? 500 : total, // TMDB caps discover at 500 pages
  );
}

///Parses Genres from TMDB and makes them into genre objects
List<Genre> parseGenres(String body) {
  final json = jsonDecode(body) as Map<String, dynamic>;
  final list = (json['genres'] ?? const []) as List;
  return List.unmodifiable(
    list.map((e) {
      final m = e as Map<String, dynamic>;
      return Genre(id: m['id'] as int, name: m['name'] as String);
    }),
  );
}
