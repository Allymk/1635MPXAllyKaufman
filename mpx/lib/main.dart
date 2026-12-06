import 'package:flutter/material.dart';

import 'app.dart';
import 'services/movie_repository.dart';
import 'viewmodels/swipes_viewmodel.dart';

void main() {
  runApp(
    MovieMatchApp(repository: TmdbRepository(), swipes: SwipesViewModel()),
  );
}
