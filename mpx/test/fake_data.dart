import 'package:mpx/models/movie.dart';
import 'package:mpx/services/movie_repository.dart';

///fake data for testing
const inception = Movie(
  id: 1,
  title: 'Inception',
  overview: 'A thief who steals secrets through dreams.',
  releaseDate: '2010-07-16',
  voteAverage: 8.4,
  genreIds: [28],
);

const parasite = Movie(
  id: 2,
  title: 'Parasite',
  overview: 'Two families, one house.',
  releaseDate: '2019-05-30',
  voteAverage: 8.5,
  genreIds: [18],
);

class FakeMovieRepository implements MovieRepository {
  FakeMovieRepository({
    this.movies = const [inception, parasite],
    this.failuresBeforeSuccess = 0,
  });

  final List<Movie> movies;
  int failuresBeforeSuccess;

  @override
  Future<List<Genre>> fetchGenres() async {
    if (failuresBeforeSuccess > 0) {
      failuresBeforeSuccess--;
      throw const MovieApiException(MovieErrorType.network);
    }
    return const [Genre(id: 28, name: 'Action'), Genre(id: 18, name: 'Drama')];
  }

  @override
  Future<MoviePage> fetchMovies({int? genreId, required int page}) async {
    return MoviePage(
      movies: movies
          .where((m) => genreId == null || m.genreIds.contains(genreId))
          .toList(),
      page: page,
      totalPages: 1,
    );
  }
}
