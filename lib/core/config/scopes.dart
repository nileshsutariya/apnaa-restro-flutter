class AppScopes {
  AppScopes._();

  static const String dashboard = 'DASHBOARD';
  static const String pos = 'POS';
  static const String customerDisplay = 'CUSTOMER_DISPLAY';
  static const String kitchenDisplay = 'KITCHEN_DISPLAY';
  static const String orderStatusDisplay = 'ORDER_STATUS_DISPLAY';
  static const String orderStatus = 'ORDER_STATUS';
  static const String orders = 'ORDERS';
  static const String kitchen = 'KITCHEN';
  static const String reservations = 'RESERVATIONS';
  static const String viewReservations = 'VIEW_RESERVATIONS';
  static const String manageReservations = 'MANAGE_RESERVATIONS';
  static const String customers = 'CUSTOMERS';
  static const String viewCustomers = 'VIEW_CUSTOMERS';
  static const String manageCustomers = 'MANAGE_CUSTOMERS';
  static const String invoices = 'INVOICES';
  static const String membership = 'MEMBERSHIP';
  static const String inventory = 'INVENTORY';
  static const String viewInventory = 'VIEW_INVENTORY';
  static const String manageInventory = 'MANAGE_INVENTORY';
  static const String settings = 'SETTINGS';
  static const String reports = 'REPORTS';
  static const String feedback = 'FEEDBACK';
  static const String user = 'USER';
  static const String instaCommerce = 'INSTACOMMERCE';

  static const List<String> allScopes = [
    dashboard,
    pos,
    orders,
    kitchen,
    reservations,
    viewReservations,
    manageReservations,
    customers,
    viewCustomers,
    manageCustomers,
    invoices,
    inventory,
    reports,
    feedback,
    settings,
  ];
}

class PlanFeatures {
  PlanFeatures._();

  static const String dashboard = 'DASHBOARD';
  static const String pos = 'POS';
  static const String orders = 'ORDERS';
  static const String kitchen = 'KITCHEN';
  static const String reservations = 'RESERVATIONS';
  static const String customers = 'CUSTOMERS';
  static const String invoices = 'INVOICES';
  static const String membership = 'MEMBERSHIP';
  static const String inventory = 'INVENTORY';
  static const String settings = 'SETTINGS';
  static const String reports = 'REPORTS';
  static const String feedback = 'FEEDBACK';
  static const String user = 'USER';
  static const String qrMenu = 'QRMENU';
  static const String instaCommerce = 'INSTACOMMERCE';
}
