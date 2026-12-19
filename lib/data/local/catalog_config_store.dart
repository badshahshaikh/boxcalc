
import 'package:flutter/foundation.dart';

import '../../domain/models/catalog_config.dart';
import 'catalog_rates_local_repo.dart';

class CatalogConfigStore extends ChangeNotifier {
  CatalogConfigStore({CatalogRatesLocalRepo? repo}) : _repo = repo ?? CatalogRatesLocalRepo();
  final CatalogRatesLocalRepo _repo;
  CatalogConfig _config = CatalogRatesLocalRepo.seed();
  bool _loading = true;
  CatalogConfig get config => _config;
  bool get loading => _loading;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _config = await _repo.load();
    _loading = false;
    notifyListeners();
  }

  Future<void> save(CatalogConfig config) async {
    _config = config;
    notifyListeners();
    await _repo.save(config);
  }
}
