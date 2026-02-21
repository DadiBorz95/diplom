import 'package:flutter/material.dart';
import '../models/index.dart';
import '../utils/index.dart';

class AppointmentDetailScreen extends StatelessWidget {
  final Appointment appointment;

  const AppointmentDetailScreen({
    Key? key,
    required this.appointment,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали записи'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with status
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1E3A8A),
                    const Color(0xFF0369A1),
                  ],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      ColorUtil.getStatusLabel(appointment.status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    CurrencyFormatUtil.formatCurrency(
                      appointment.totalCost,
                    ),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Общая стоимость',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Информация о записи
                  _buildSectionTitle('Информация о записи'),
                  const SizedBox(height: 12),
                  _buildDetailItem(
                    icon: Icons.event_rounded,
                    label: 'Дата и время',
                    value: DateFormatUtil.formatDateTime(
                      appointment.appointmentDate,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailItem(
                    icon: Icons.task_rounded,
                    label: 'Номер записи',
                    value: '#${appointment.id}',
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Статус
                  _buildSectionTitle('Статус'),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: ColorUtil.getStatusColor(appointment.status)
                          .withOpacity(0.1),
                      border: Border.all(
                        color: ColorUtil.getStatusColor(appointment.status)
                            .withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getStatusIcon(),
                          color: ColorUtil.getStatusColor(appointment.status),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ColorUtil.getStatusLabel(appointment.status),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: ColorUtil.getStatusColor(
                                  appointment.status,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getStatusDescription(),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  if (appointment.completionDate != null) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Дата завершения'),
                    const SizedBox(height: 12),
                    _buildDetailItem(
                      icon: Icons.check_circle_rounded,
                      label: 'Завершено',
                      value: DateFormatUtil.formatDate(
                        appointment.completionDate!,
                      ),
                    ),
                  ],
                  
                  if (appointment.notes.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Примечания'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey[50],
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Text(
                        appointment.notes,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Вернуться'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF1E3A8A),
            size: 24,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (appointment.status.toString().split('.').last) {
      case 'completed':
        return Icons.check_circle;
      case 'confirmed':
        return Icons.verified;
      case 'pending':
        return Icons.schedule;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusDescription() {
    switch (appointment.status.toString().split('.').last) {
      case 'completed':
        return 'Запись выполнена';
      case 'confirmed':
        return 'Запись подтверждена';
      case 'pending':
        return 'Ожидание подтверждения';
      case 'cancelled':
        return 'Запись отменена';
      default:
        return 'Неизвестный статус';
    }
  }
}
