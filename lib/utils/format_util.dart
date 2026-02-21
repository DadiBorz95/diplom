import 'package:flutter/material.dart';

class CurrencyFormatUtil {
  static String formatCurrency(double amount) {
    return '${amount.toStringAsFixed(2)} ₽';
  }

  static String formatPrice(double price) {
    return price.toStringAsFixed(2);
  }

  static double parsePrice(String price) {
    return double.tryParse(price.replaceAll(',', '.')) ?? 0.0;
  }
}

class ValidationUtil {
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  static bool isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^\d{10,}$');
    return phoneRegex.hasMatch(phone.replaceAll(RegExp(r'\D'), ''));
  }

  static bool isValidVIN(String vin) {
    return vin.length == 17;
  }

  static bool isValidLicensePlate(String plate) {
    return plate.isNotEmpty && plate.length >= 4;
  }
}

class ColorUtil {
  static Color getStatusColor(dynamic status) {
    String statusStr = status.toString().split('.').last;
    
    switch (statusStr) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  static String getStatusLabel(dynamic status) {
    String statusStr = status.toString().split('.').last;
    
    switch (statusStr) {
      case 'completed':
        return 'Завершено';
      case 'pending':
        return 'В ожидании';
      case 'confirmed':
        return 'Подтверждено';
      case 'cancelled':
        return 'Отменено';
      default:
        return 'Неизвестно';
    }
  }
}
