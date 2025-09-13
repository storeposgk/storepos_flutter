import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class PreferencesService {
  static const String _taxRateKey = 'tax_rate';
  static const String _businessNameKey = 'business_name';
  static const String _businessAddressKey = 'business_address';
  static const String _businessPhoneKey = 'business_phone';
  static const String _businessVatKey = 'business_vat';
  static const String _currencyKey = 'currency';
  static const String _lowStockThresholdKey = 'low_stock_threshold';

  static Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  // Tax rate
  static Future<void> setTaxRate(double rate) async {
    final prefs = await _prefs;
    await prefs.setDouble(_taxRateKey, rate);
  }

  static Future<double> getTaxRate() async {
    final prefs = await _prefs;
    return prefs.getDouble(_taxRateKey) ?? 0.15; // Default 15%
  }

  // Business information
  static Future<void> setBusinessName(String name) async {
    final prefs = await _prefs;
    await prefs.setString(_businessNameKey, name);
  }

  static Future<String> getBusinessName() async {
    final prefs = await _prefs;
    return prefs.getString(_businessNameKey) ?? 'De Madyt';
  }

  static Future<void> setBusinessAddress(String address) async {
    final prefs = await _prefs;
    await prefs.setString(_businessAddressKey, address);
  }

  static Future<String> getBusinessAddress() async {
    final prefs = await _prefs;
    return prefs.getString(_businessAddressKey) ?? 'Juba, Jebel\nJuba, town';
  }

  static Future<void> setBusinessPhone(String phone) async {
    final prefs = await _prefs;
    await prefs.setString(_businessPhoneKey, phone);
  }

  static Future<String> getBusinessPhone() async {
    final prefs = await _prefs;
    return prefs.getString(_businessPhoneKey) ?? '+211982652822';
  }

  static Future<void> setBusinessVat(String vat) async {
    final prefs = await _prefs;
    await prefs.setString(_businessVatKey, vat);
  }

  static Future<String> getBusinessVat() async {
    final prefs = await _prefs;
    return prefs.getString(_businessVatKey) ?? '20';
  }

  // Currency
  static Future<void> setCurrency(String currency) async {
    final prefs = await _prefs;
    await prefs.setString(_currencyKey, currency);
  }

  static Future<String> getCurrency() async {
    final prefs = await _prefs;
    return prefs.getString(_currencyKey) ?? 'SSP';
  }

  // Low stock threshold
  static Future<void> setLowStockThreshold(int threshold) async {
    final prefs = await _prefs;
    await prefs.setInt(_lowStockThresholdKey, threshold);
  }

  static Future<int> getLowStockThreshold() async {
    final prefs = await _prefs;
    return prefs.getInt(_lowStockThresholdKey) ?? 5;
  }

  // Clear all preferences
  static Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}
