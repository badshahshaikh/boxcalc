
import '../models/enums.dart';

enum Permission {
  viewCatalog,
  calculatePrice,
  placeOrder,
  bookSample,
  viewOwnOrders,
  viewOwnProfile,
  editOwnProfile,
  manageRates,
  manageRatesAndPresets,
  manageCatalog,
  viewAllOrders,
  viewAllCustomers,
  viewBilling,
  updateOrderStatus,
  viewProductionQueue,
}

class RbacPolicy {
  static const Map<UserRole, Set<Permission>> _matrix = {
    UserRole.customer: {
      Permission.viewCatalog,
      Permission.calculatePrice,
      Permission.placeOrder,
      Permission.bookSample,
      Permission.viewOwnOrders,
      Permission.viewOwnProfile,
      Permission.editOwnProfile,
    },
    UserRole.adminSeller: {
      Permission.viewCatalog,
      Permission.calculatePrice,
      Permission.placeOrder,
      Permission.bookSample,
      Permission.viewOwnOrders,
      Permission.viewOwnProfile,
      Permission.editOwnProfile,
      Permission.manageRates,
      Permission.manageRatesAndPresets,
      Permission.manageCatalog,
      Permission.viewAllOrders,
      Permission.viewAllCustomers,
      Permission.viewBilling,
      Permission.updateOrderStatus,
      Permission.viewProductionQueue,
    },
    UserRole.production: {
      Permission.viewProductionQueue,
    },
  };

  static bool can(UserRole role, Permission permission) {
    return _matrix[role]?.contains(permission) ?? false;
  }

  static Set<Permission> permissionsFor(UserRole role) => {...?_matrix[role]};

  static void check(UserRole role, Permission permission) {
    if (!can(role, permission)) {
      throw RbacDeniedException(role: role, permission: permission);
    }
  }
}

class RbacDeniedException implements Exception {
  final UserRole role;
  final Permission permission;
  const RbacDeniedException({required this.role, required this.permission});

  @override
  String toString() => 'RbacDeniedException(role: ${role.name}, permission: ${permission.name})';
}
