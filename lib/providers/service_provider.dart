import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/database_service.dart';

class ServiceProvider with ChangeNotifier {
  List<ServiceType> _services = [];
  ServiceType? _selectedService;
  bool _isLoading = false;

  List<ServiceType> get services => _services;
  ServiceType? get selectedService => _selectedService;
  bool get isLoading => _isLoading;

  Future<void> loadServices() async {
    _isLoading = true;
    notifyListeners();
    try {
      _services = await DatabaseService.getServices();
    } catch (e) {
      debugPrint('Error loading services: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addService(ServiceType service) async {
    try {
      final id = await DatabaseService.insertService(service);
      service.id = id;
      _services.add(service);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding service: $e');
    }
  }

  Future<void> updateService(ServiceType service) async {
    try {
      await DatabaseService.updateService(service);
      final index = _services.indexWhere((s) => s.id == service.id);
      if (index != -1) {
        _services[index] = service;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating service: $e');
    }
  }

  Future<void> deleteService(int id) async {
    try {
      await DatabaseService.deleteService(id);
      _services.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting service: $e');
    }
  }

  void selectService(ServiceType service) {
    _selectedService = service;
    notifyListeners();
  }

  void clearSelection() {
    _selectedService = null;
    notifyListeners();
  }
}
