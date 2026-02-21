import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/index.dart';

class DatabaseService {
  static Database? _database;
  static const String dbName = 'autoservice.db';

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  static Future<Database> _initDb() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, dbName);

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await _createTables(db);
      },
    );
  }

  static Future<void> _createTables(Database db) async {
    // Clients table
    await db.execute('''
      CREATE TABLE clients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        address TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Vehicles table
    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        clientId INTEGER NOT NULL,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        licensePlate TEXT NOT NULL UNIQUE,
        vin TEXT NOT NULL UNIQUE,
        year INTEGER NOT NULL,
        fuelType TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (clientId) REFERENCES clients (id)
      )
    ''');

    // ServiceTypes table
    await db.execute('''
      CREATE TABLE serviceTypes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price REAL NOT NULL,
        estimatedMinutes INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Employees table
    await db.execute('''
      CREATE TABLE employees (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        specialization TEXT NOT NULL,
        role TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        hireDate TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Appointments table
    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        clientId INTEGER NOT NULL,
        vehicleId INTEGER NOT NULL,
        serviceId INTEGER NOT NULL,
        employeeId INTEGER,
        appointmentDate TEXT NOT NULL,
        completionDate TEXT,
        status TEXT NOT NULL,
        totalCost REAL NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (clientId) REFERENCES clients (id),
        FOREIGN KEY (vehicleId) REFERENCES vehicles (id),
        FOREIGN KEY (serviceId) REFERENCES serviceTypes (id),
        FOREIGN KEY (employeeId) REFERENCES employees (id)
      )
    ''');

    // Notifications table
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        clientId INTEGER,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        type TEXT NOT NULL,
        isRead INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        actionUrl TEXT,
        FOREIGN KEY (clientId) REFERENCES clients (id)
      )
    ''');
  }

  // CRUD Operations for Clients
  static Future<int> insertClient(Client client) async {
    final db = await database;
    return await db.insert('clients', client.toMap());
  }

  static Future<List<Client>> getClients() async {
    final db = await database;
    final maps = await db.query('clients');
    return List.generate(maps.length, (i) => Client.fromMap(maps[i]));
  }

  static Future<Client?> getClient(int id) async {
    final db = await database;
    final maps = await db.query(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Client.fromMap(maps.first);
    }
    return null;
  }

  static Future<int> updateClient(Client client) async {
    final db = await database;
    return await db.update(
      'clients',
      client.toMap(),
      where: 'id = ?',
      whereArgs: [client.id],
    );
  }

  static Future<int> deleteClient(int id) async {
    final db = await database;
    return await db.delete(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Operations for Vehicles
  static Future<int> insertVehicle(Vehicle vehicle) async {
    final db = await database;
    return await db.insert('vehicles', vehicle.toMap());
  }

  static Future<List<Vehicle>> getVehicles() async {
    final db = await database;
    final maps = await db.query('vehicles');
    return List.generate(maps.length, (i) => Vehicle.fromMap(maps[i]));
  }

  static Future<List<Vehicle>> getClientVehicles(int clientId) async {
    final db = await database;
    final maps = await db.query(
      'vehicles',
      where: 'clientId = ?',
      whereArgs: [clientId],
    );
    return List.generate(maps.length, (i) => Vehicle.fromMap(maps[i]));
  }

  static Future<int> updateVehicle(Vehicle vehicle) async {
    final db = await database;
    return await db.update(
      'vehicles',
      vehicle.toMap(),
      where: 'id = ?',
      whereArgs: [vehicle.id],
    );
  }

  static Future<int> deleteVehicle(int id) async {
    final db = await database;
    return await db.delete(
      'vehicles',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Operations for ServiceTypes
  static Future<int> insertService(ServiceType service) async {
    final db = await database;
    return await db.insert('serviceTypes', service.toMap());
  }

  static Future<List<ServiceType>> getServices() async {
    final db = await database;
    final maps = await db.query('serviceTypes');
    return List.generate(maps.length, (i) => ServiceType.fromMap(maps[i]));
  }

  static Future<ServiceType?> getService(int id) async {
    final db = await database;
    final maps = await db.query(
      'serviceTypes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return ServiceType.fromMap(maps.first);
    }
    return null;
  }

  static Future<int> updateService(ServiceType service) async {
    final db = await database;
    return await db.update(
      'serviceTypes',
      service.toMap(),
      where: 'id = ?',
      whereArgs: [service.id],
    );
  }

  static Future<int> deleteService(int id) async {
    final db = await database;
    return await db.delete(
      'serviceTypes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Operations for Employees
  static Future<int> insertEmployee(Employee employee) async {
    final db = await database;
    return await db.insert('employees', employee.toMap());
  }

  static Future<List<Employee>> getEmployees() async {
    final db = await database;
    final maps = await db.query('employees');
    return List.generate(maps.length, (i) => Employee.fromMap(maps[i]));
  }

  static Future<List<Employee>> getActiveEmployees() async {
    final db = await database;
    final maps = await db.query(
      'employees',
      where: 'isActive = ?',
      whereArgs: [1],
    );
    return List.generate(maps.length, (i) => Employee.fromMap(maps[i]));
  }

  static Future<int> updateEmployee(Employee employee) async {
    final db = await database;
    return await db.update(
      'employees',
      employee.toMap(),
      where: 'id = ?',
      whereArgs: [employee.id],
    );
  }

  static Future<int> deleteEmployee(int id) async {
    final db = await database;
    return await db.delete(
      'employees',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Operations for Appointments
  static Future<int> insertAppointment(Appointment appointment) async {
    final db = await database;
    return await db.insert('appointments', appointment.toMap());
  }

  static Future<List<Appointment>> getAppointments() async {
    final db = await database;
    final maps = await db.query('appointments', orderBy: 'appointmentDate DESC');
    return List.generate(maps.length, (i) => Appointment.fromMap(maps[i]));
  }

  static Future<List<Appointment>> getClientAppointments(int clientId) async {
    final db = await database;
    final maps = await db.query(
      'appointments',
      where: 'clientId = ?',
      whereArgs: [clientId],
      orderBy: 'appointmentDate DESC',
    );
    return List.generate(maps.length, (i) => Appointment.fromMap(maps[i]));
  }

  static Future<List<Appointment>> getUpcomingAppointments() async {
    final db = await database;
    final now = DateTime.now();
    final maps = await db.query(
      'appointments',
      where: 'appointmentDate > ? AND status != ?',
      whereArgs: [now.toIso8601String(), 'cancelled'],
      orderBy: 'appointmentDate ASC',
    );
    return List.generate(maps.length, (i) => Appointment.fromMap(maps[i]));
  }

  static Future<int> updateAppointment(Appointment appointment) async {
    final db = await database;
    return await db.update(
      'appointments',
      appointment.toMap(),
      where: 'id = ?',
      whereArgs: [appointment.id],
    );
  }

  static Future<int> deleteAppointment(int id) async {
    final db = await database;
    return await db.delete(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Operations for Notifications
  static Future<int> insertNotification(NotificationModel notification) async {
    final db = await database;
    return await db.insert('notifications', notification.toMap());
  }

  static Future<List<NotificationModel>> getNotifications() async {
    final db = await database;
    final maps = await db.query('notifications', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => NotificationModel.fromMap(maps[i]));
  }

  static Future<List<NotificationModel>> getUnreadNotifications() async {
    final db = await database;
    final maps = await db.query(
      'notifications',
      where: 'isRead = ?',
      whereArgs: [0],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => NotificationModel.fromMap(maps[i]));
  }

  static Future<int> markNotificationAsRead(int id) async {
    final db = await database;
    return await db.update(
      'notifications',
      {'isRead': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> deleteNotification(int id) async {
    final db = await database;
    return await db.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
