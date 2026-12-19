
import '../models/customer_profile.dart';

abstract class CustomerRepo {
  Future<void> upsert(CustomerProfile profile);
  Future<CustomerProfile?> getById(String id);
  Future<CustomerProfile?> findByPhone(String phone);
  Future<List<CustomerProfile>> list();
}
