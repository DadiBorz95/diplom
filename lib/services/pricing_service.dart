import '../models/index.dart';
import 'database_service.dart';

class PricingService {
  // Calculate total cost with discounts if applicable
  static Future<double> calculateAppointmentCost(
    int serviceId, {
    double? discountPercent,
  }) async {
    final service = await DatabaseService.getService(serviceId);
    if (service == null) return 0.0;

    double baseCost = service.price;

    if (discountPercent != null && discountPercent > 0) {
      final discount = baseCost * (discountPercent / 100);
      baseCost -= discount;
    }

    return baseCost;
  }

  // Generate cost report for appointment
  static Future<Map<String, dynamic>> generateAppointmentCostReport(
    Appointment appointment,
  ) async {
    final service = await DatabaseService.getService(appointment.serviceId);
    final vehicle = await DatabaseService.getVehicles()
        .then((vehicles) => vehicles.firstWhere(
          (v) => v.id == appointment.vehicleId,
          orElse: () => throw Exception('Vehicle not found'),
        ));

    return {
      'serviceType': service?.name ?? 'Unknown',
      'baseCost': service?.price ?? 0.0,
      'totalCost': appointment.totalCost,
      'vehicle': '${vehicle.brand} ${vehicle.model}',
      'appointmentDate': appointment.appointmentDate,
      'status': appointment.status.toString().split('.').last,
    };
  }

  // Get revenue statistics
  static Future<Map<String, dynamic>> getRevenueStats() async {
    final appointments = await DatabaseService.getAppointments();

    final completedAppointments = appointments
        .where((a) => a.status == AppointmentStatus.completed)
        .toList();

    double totalRevenue = 0;
    for (var appointment in completedAppointments) {
      totalRevenue += appointment.totalCost;
    }

    final now = DateTime.now();
    final thisMonth = completedAppointments.where((a) {
      return a.completionDate != null &&
          a.completionDate!.month == now.month &&
          a.completionDate!.year == now.year;
    }).length;

    final thisYear = completedAppointments.where((a) {
      return a.completionDate != null && a.completionDate!.year == now.year;
    }).length;

    return {
      'totalRevenue': totalRevenue,
      'completedAppointments': completedAppointments.length,
      'thisMonthAppointments': thisMonth,
      'thisYearAppointments': thisYear,
      'averageCost': completedAppointments.isEmpty
          ? 0.0
          : totalRevenue / completedAppointments.length,
    };
  }

  // Get service popularity
  static Future<List<Map<String, dynamic>>> getServicePopularity() async {
    final appointments = await DatabaseService.getAppointments();
    final services = await DatabaseService.getServices();

    final serviceCount = <int, int>{};
    for (var appointment in appointments) {
      serviceCount[appointment.serviceId] =
          (serviceCount[appointment.serviceId] ?? 0) + 1;
    }

    final result = <Map<String, dynamic>>[];
    serviceCount.forEach((serviceId, count) {
      final service = services.firstWhere(
        (s) => s.id == serviceId,
        orElse: () => ServiceType(
          name: 'Unknown',
          description: '',
          price: 0,
          estimatedMinutes: 0,
        ),
      );
      result.add({
        'service': service.name,
        'count': count,
        'price': service.price,
        'totalRevenue': service.price * count,
      });
    });

    result.sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));
    return result;
  }
}
