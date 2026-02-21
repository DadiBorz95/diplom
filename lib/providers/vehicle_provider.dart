import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/database_service.dart';

class VehicleProvider with ChangeNotifier {
  List<Vehicle> _vehicles = [];
  Vehicle? _selectedVehicle;
  bool _isLoading = false;

  List<Vehicle> get vehicles => _vehicles;
  Vehicle? get selectedVehicle => _selectedVehicle;
  bool get isLoading => _isLoading;

  Future<void> loadVehicles() async {
    _isLoading = true;
    notifyListeners();
    try {
      _vehicles = await DatabaseService.getVehicles();
    } catch (e) {
      debugPrint('Error loading vehicles: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadClientVehicles(int clientId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _vehicles = await DatabaseService.getClientVehicles(clientId);
    } catch (e) {
      debugPrint('Error loading client vehicles: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    try {
      final id = await DatabaseService.insertVehicle(vehicle);
      vehicle.id = id;
      _vehicles.add(vehicle);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding vehicle: $e');
    }
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    try {
      await DatabaseService.updateVehicle(vehicle);
      final index = _vehicles.indexWhere((v) => v.id == vehicle.id);
      if (index != -1) {
        _vehicles[index] = vehicle;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating vehicle: $e');
    }
  }

  Future<void> deleteVehicle(int id) async {
    try {
      await DatabaseService.deleteVehicle(id);
      _vehicles.removeWhere((v) => v.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting vehicle: $e');
    }
  }

  void selectVehicle(Vehicle vehicle) {
    _selectedVehicle = vehicle;
    notifyListeners();
  }

  void clearSelection() {
    _selectedVehicle = null;
    notifyListeners();
  }
}
