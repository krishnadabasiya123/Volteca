// import 'package:voltaca/core/app/all_import_files.dart';

// class Apis {
//   Apis._();

//   static String baseUrl = databaseUrl;

//   static final String getLanguage = api('getlanguage');
//   static final String login = api('employee/login');
//   static final String getProfile = api('employee/profile');

//   static String api(String url, {String? version = 'v1'}) {
//     var localBaseUrl = baseUrl;

//     if (localBaseUrl.endsWith('/')) {
//       localBaseUrl = localBaseUrl.substring(0, localBaseUrl.length - 1);
//     }

//     final prefix = (version != null && version.isNotEmpty) ? '/$version' : '';

//     if (localBaseUrl.endsWith('/api')) {
//       return '$localBaseUrl$prefix/$url';
//     } else {
//       return '$localBaseUrl/api$prefix/$url';
//     }
//   }
// }

import 'package:voltaca/core/app/all_import_files.dart';

class Apis {
  Apis._();

  static String baseUrl = databaseUrl;

  static const String _employeePrefix = 'employee';

  static final String getLanguage = api('getlanguage');

  static final String login = employeeApi('login');
  static final String logout = employeeApi('logout');
  static final String getProfile = employeeApi('profile');
  static final String updateProfile = employeeApi('updateProfile');
  static final String changePassword = employeeApi('changePassword');
  static final String getBrands = employeeApi('getBrands');
  static final String getCategories = employeeApi('getCategories');
  static final String getProducts = employeeApi('getProducts');
  static final String getCustomers = employeeApi('getCustomers');
  static final String getCountry = api('getCountries');
  static final String getState = api('getStates');
  static final String getCities = api('getCities');
  static final String addCustomer = employeeApi('add_customer');
  static final String updateCustomer = employeeApi('update_customer');
  static final String getQuotation = employeeApi('getQuotationList');
  static final String addQuotation = employeeApi('addQuotation');
  static final String deleteQuotationItem = employeeApi('deleteQuotationItem');
  static final String deleteQuotation = employeeApi('deleteQuotation');
  static final String getQuotationProducts = employeeApi('getQuotationProducts');
  static final String updateQuotation = employeeApi('editQuotationItem');
  static final String updateAddProductQuotation = employeeApi('addQuotationItem');
  static final String changeQuotationStatus = employeeApi('updateQuotationStatus');
  static final String downloadQuotationPdf = employeeApi('downloadQuotationPdf');
  static final String getOrders = employeeApi('listOrders');
  static final String getOrderProductsById = employeeApi('getOrderProducts');
  static final String createOrder = employeeApi('placeOrder');
  static final String changeOrderStatus = employeeApi('updateOrderStatus');
  static final String deleteOrder = employeeApi('deleteOrder');
  static final String deleteOrderItem = employeeApi('deleteOrderItem');
  static final String updateOrderItem = employeeApi('updateOrderItem');
  static final String addOrderItem = employeeApi('addOrderItem');
  static final String updateDeliveredQty = employeeApi('updatePartialOrder');
  static final String getSalesTarget = employeeApi('getSalesTarget');
  static final String getQuotationReport = employeeApi('getReport');
  static final String dailySalesChart = employeeApi('getDailySalesChart');
  static final String getTopSellingProducts = employeeApi('getTopSellingProducts');
  static final String getTaxes = employeeApi('getTaxes');

  // Common API builder
  static String api(String url, {String? version = 'v1'}) {
    return _buildUrl(url, version: version);
  }

  // Employee API builder
  static String employeeApi(String url, {String? version = 'v1'}) {
    return _buildUrl('$_employeePrefix/$url', version: version);
  }

  static String _buildUrl(String url, {String? version}) {
    var localBaseUrl = baseUrl;

    if (localBaseUrl.endsWith('/')) {
      localBaseUrl = localBaseUrl.substring(0, localBaseUrl.length - 1);
    }

    // Avoid duplicate /api
    if (!localBaseUrl.endsWith('/api')) {
      localBaseUrl = '$localBaseUrl/api';
    }

    final prefix = (version != null && version.isNotEmpty) ? '/$version' : '';

    return '$localBaseUrl$prefix/$url';
  }
}
