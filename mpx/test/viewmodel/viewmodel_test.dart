import 'package:flutter_test/flutter_test.dart';
import 'package:mpx/viewmodels/discover_viewmodel.dart';
import 'package:mpx/viewmodels/load_status.dart';

import '../fake_data.dart';

void main() {
  group('DiscoverViewModel Tests', () {
    test('load() moves from loading to loaded with a deck', () async {
      final vm = DiscoverViewModel(FakeMovieRepository(), isSeen: (_) => false);
      expect(vm.state.status, LoadStatus.loading);

      await vm.load();

      expect(vm.state.status, LoadStatus.loaded);
      expect(vm.state.deck.length, 2);
      expect(vm.state.genreNames(inception), 'Action');
    });
  });
}
