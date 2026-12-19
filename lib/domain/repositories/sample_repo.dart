
import '../models/sample_request.dart';
import '../models/enums.dart';

abstract class SampleRepo {
  Future<void> save(SampleRequest request);
  Future<SampleRequest?> getById(String id);
  Future<List<SampleRequest>> list({String? phone, SampleStatus? status});
}
