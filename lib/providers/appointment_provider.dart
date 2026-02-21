import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/database_service.dart';

class AppointmentProvider with ChangeNotifier {
  List<Appointment> _appointments = [];
  List<Appointment> _upcomingAppointments = [];
  Appointment? _selectedAppointment;
  bool _isLoading = false;

  List<Appointment> get appointments => _appointments;
  List<Appointment> get upcomingAppointments => _upcomingAppointments;
  Appointment? get selectedAppointment => _selectedAppointment;
  bool get isLoading => _isLoading;

  Future<void> loadAppointments() async {
    _isLoading = true;
    notifyListeners();
    try {
      _appointments = await DatabaseService.getAppointments();
    } catch (e) {
      debugPrint('Error loading appointments: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadUpcomingAppointments() async {
    try {
      _upcomingAppointments = await DatabaseService.getUpcomingAppointments();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading upcoming appointments: $e');
    }
  }

  Future<void> loadClientAppointments(int clientId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _appointments =
          await DatabaseService.getClientAppointments(clientId);
    } catch (e) {
      debugPrint('Error loading client appointments: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addAppointment(Appointment appointment) async {
    try {
      final id = await DatabaseService.insertAppointment(appointment);
      appointment.id = id;
      _appointments.add(appointment);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding appointment: $e');
    }
  }

  Future<void> updateAppointment(Appointment appointment) async {
    try {
      await DatabaseService.updateAppointment(appointment);
      final index = _appointments.indexWhere((a) => a.id == appointment.id);
      if (index != -1) {
        _appointments[index] = appointment;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating appointment: $e');
    }
  }

  Future<void> deleteAppointment(int id) async {
    try {
      await DatabaseService.deleteAppointment(id);
      _appointments.removeWhere((a) => a.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting appointment: $e');
    }
  }

  void selectAppointment(Appointment appointment) {
    _selectedAppointment = appointment;
    notifyListeners();
  }

  void clearSelection() {
    _selectedAppointment = null;
    notifyListeners();
  }
}
