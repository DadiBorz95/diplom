import 'package:flutter/material.dart';
import '../models/index.dart';
import '../services/database_service.dart';

class ClientProvider with ChangeNotifier {
  List<Client> _clients = [];
  Client? _selectedClient;
  bool _isLoading = false;

  List<Client> get clients => _clients;
  Client? get selectedClient => _selectedClient;
  bool get isLoading => _isLoading;

  Future<void> loadClients() async {
    _isLoading = true;
    notifyListeners();
    try {
      _clients = await DatabaseService.getClients();
    } catch (e) {
      debugPrint('Error loading clients: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addClient(Client client) async {
    try {
      final id = await DatabaseService.insertClient(client);
      client.id = id;
      _clients.add(client);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding client: $e');
    }
  }

  Future<void> updateClient(Client client) async {
    try {
      await DatabaseService.updateClient(client);
      final index = _clients.indexWhere((c) => c.id == client.id);
      if (index != -1) {
        _clients[index] = client;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating client: $e');
    }
  }

  Future<void> deleteClient(int id) async {
    try {
      await DatabaseService.deleteClient(id);
      _clients.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting client: $e');
    }
  }

  void selectClient(Client client) {
    _selectedClient = client;
    notifyListeners();
  }

  void clearSelection() {
    _selectedClient = null;
    notifyListeners();
  }
}
