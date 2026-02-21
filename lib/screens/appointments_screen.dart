import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/index.dart';
import '../widgets/index.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    await context.read<AppointmentProvider>().loadAppointments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('История записей'),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadAppointments,
        child: Consumer<AppointmentProvider>(
          builder: (context, appointmentProvider, _) {
            if (appointmentProvider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (appointmentProvider.appointments.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_busy_rounded,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Нет записей',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // Statistics header
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Всего',
                        appointmentProvider.appointments.length.toString(),
                        const Color(0xFF1E3A8A),
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.grey[300],
                      ),
                      _buildStatItem(
                        'Активных',
                        appointmentProvider.appointments
                            .where((a) {
                              final status =
                                  a.status.toString().split('.').last;
                              return status != 'cancelled' &&
                                  status != 'completed';
                            })
                            .length
                            .toString(),
                        const Color(0xFF16A34A),
                      ),
                    ],
                  ),
                ),
                
                // Appointments list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: appointmentProvider.appointments.length,
                    itemBuilder: (context, index) {
                      final appointment =
                          appointmentProvider.appointments[index];
                      return AppointmentCard(
                        appointment: appointment,
                        onTap: () {
                          Navigator.of(context).pushNamed(
                            '/appointment-detail',
                            arguments: appointment,
                          );
                        },
                        onDelete: () {
                          _showDeleteConfirmation(
                            context,
                            appointment.id!,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/add-appointment');
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(BuildContext context, int appointmentId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text('Удалить запись?'),
        content: const Text(
          'Это действие невозможно отменить.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              context
                  .read<AppointmentProvider>()
                  .deleteAppointment(appointmentId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Запись удалена'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text(
              'Удалить',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
