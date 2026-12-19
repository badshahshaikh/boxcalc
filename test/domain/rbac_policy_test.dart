
import 'package:boxtrack/domain/auth/permission.dart';
import 'package:boxtrack/domain/models/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RbacPolicy', () {
    test('customer can place order and view own data but cannot manage rates', () {
      expect(RbacPolicy.can(UserRole.customer, Permission.placeOrder), isTrue);
      expect(RbacPolicy.can(UserRole.customer, Permission.bookSample), isTrue);
      expect(RbacPolicy.can(UserRole.customer, Permission.viewOwnOrders), isTrue);
      expect(RbacPolicy.can(UserRole.customer, Permission.manageRates), isFalse);
      expect(RbacPolicy.can(UserRole.customer, Permission.viewAllOrders), isFalse);
      expect(RbacPolicy.can(UserRole.customer, Permission.viewProductionQueue), isFalse);
    });

    test('adminSeller can manage rates/catalog and view inbox/billing', () {
      expect(RbacPolicy.can(UserRole.adminSeller, Permission.manageRates), isTrue);
      expect(RbacPolicy.can(UserRole.adminSeller, Permission.manageCatalog), isTrue);
      expect(RbacPolicy.can(UserRole.adminSeller, Permission.viewAllOrders), isTrue);
      expect(RbacPolicy.can(UserRole.adminSeller, Permission.viewBilling), isTrue);
      expect(RbacPolicy.can(UserRole.adminSeller, Permission.updateOrderStatus), isTrue);
    });

    test('production can only view production queue', () {
      expect(RbacPolicy.can(UserRole.production, Permission.viewProductionQueue), isTrue);
      expect(RbacPolicy.can(UserRole.production, Permission.viewCatalog), isFalse);
      expect(RbacPolicy.can(UserRole.production, Permission.placeOrder), isFalse);
      expect(RbacPolicy.can(UserRole.production, Permission.viewAllCustomers), isFalse);
      expect(RbacPolicy.can(UserRole.production, Permission.viewBilling), isFalse);
      expect(RbacPolicy.can(UserRole.production, Permission.manageRates), isFalse);
    });

    test('check throws for denied permission', () {
      expect(
        () => RbacPolicy.check(UserRole.production, Permission.viewBilling),
        throwsA(isA<RbacDeniedException>()),
      );
    });
  });
}
