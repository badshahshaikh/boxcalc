
import '../models/order.dart';
import '../models/enums.dart';

abstract class OrderRepo {
  Future<void> save(Order order);
  Future<Order?> getById(String id);
  Future<List<Order>> list({String? customerId, OrderStatus? status});
}
