
import 'package:flutter/foundation.dart';

import '../../domain/models/enums.dart';
import '../../domain/models/sample_request.dart';
import 'sample_local_repo.dart';

class SampleStore extends ChangeNotifier {
  SampleStore({SampleLocalRepo? repo}) : _repo = repo ?? SampleLocalRepo();
  final SampleLocalRepo _repo;

  bool _loading = true;
  List<SampleRequest> _items = const [];
  String? _error;

  bool get loading => _loading;
  List<SampleRequest> get items => _items;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _items = await _repo.list();
      _error = null;
    } catch (_) {
      _error = 'Could not load sample requests.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> save(SampleRequest request) async {
    await _repo.save(request);
    await load();
  }

  Future<void> updateStatus(String id, SampleStatus status) async {
    final existing = await _repo.getById(id);
    if (existing == null) return;
    await _repo.save(existing.copyWith(status: status));
    await load();
  }
}
