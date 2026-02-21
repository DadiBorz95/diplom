import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/index.dart';
import '../widgets/index.dart';
import '../utils/index.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    final appointmentProvider = context.read<AppointmentProvider>();
    final notificationProvider = context.read<NotificationProvider>();

    await appointmentProvider.loadUpcomingAppointments();
    if (mounted) {
      await notificationProvider.loadNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Красивый эффектный header
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF1A1F2E),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF00A8FF).withOpacity(0.15),
                      const Color(0xFF0F1419),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'АвтоСервис',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Система управления автомастерской',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF8B92A1),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Индикатор статуса
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00A8FF).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF00A8FF),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '● Система в работе',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF00A8FF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              Consumer<NotificationProvider>(
                builder: (context, notificationProvider, _) {
                  final unreadCount = notificationProvider.notifications
                      .where((n) => !n.isRead)
                      .length;

                  return Padding(
                    padding: const EdgeInsets.all(8),
                    child: Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_rounded),
                          onPressed: () {
                            Navigator.of(context)
                                .pushNamed('/notifications');
                          },
                        ),
                        if (unreadCount > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B6B),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          // Основное содержимое
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Секция предстоящих записей
                  Text(
                    'Предстоящие записи',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Consumer<AppointmentProvider>(
                    builder: (context, appointmentProvider, _) {
                      if (appointmentProvider.upcomingAppointments.isEmpty) {
                        return _buildEmptyState(context, 'Нет предстоящих записей');
                      } else {
                        return SizedBox(
                          height: 140,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount:
                                appointmentProvider.upcomingAppointments.length,
                            itemBuilder: (context, index) {
                              final appointment =
                                  appointmentProvider.upcomingAppointments[index];
                              return _buildHorizontalAppointmentCard(
                                context,
                                appointment,
                              );
                            },
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 32),
                  // Главные действия
                  Text(
                    'Быстрые действия',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildActionCard(
                        context,
                        'Новая запись',
                        Icons.event_note_rounded,
                        const Color(0xFF00A8FF),
                        () =>
                            Navigator.of(context).pushNamed('/add_appointment'),
                      ),
                      _buildActionCard(
                        context,
                        'Клиенты',
                        Icons.people_rounded,
                        const Color(0xFF64B5F6),
                        () => Navigator.of(context).pushNamed('/profile'),
                      ),
                      _buildActionCard(
                        context,
                        'История',
                        Icons.history_rounded,
                        const Color(0xFFFF6B6B),
                        () => Navigator.of(context).pushNamed('/appointments'),
                      ),
                      _buildActionCard(
                        context,
                        'Отчеты',
                        Icons.bar_chart_rounded,
                        const Color(0xFFFFA726),
                        () => Navigator.of(context).pushNamed('/reports'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Статистика
                  Text(
                    'Статистика',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Consumer<AppointmentProvider>(
                    builder: (context, appointmentProvider, _) {
                      final total = appointmentProvider.appointments.length;
                      final completed = appointmentProvider.appointments
                          .where((a) => a.status == 'Завершена')
                          .length;

                      return Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              context,
                              'Всего записей',
                              total.toString(),
                              Icons.event_rounded,
                              const Color(0xFF00A8FF),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              context,
                              'Завершено',
                              completed.toString(),
                              Icons.check_circle_rounded,
                              const Color(0xFF4CAF50),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalAppointmentCard(
    BuildContext context,
    dynamic appointment,
  ) {
    final statusColor = _getStatusColor(appointment.status);

    return GestureDetector(
      onTap: () => Navigator.of(context)
          .pushNamed('/appointment_detail', arguments: appointment.id),
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF252B3A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: statusColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    appointment.clientName ?? 'Неизвестный',
                    style: Theme.of(context).textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    appointment.status,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              appointment.serviceName ?? 'Сервис',
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              DateFormatUtil.formatDateTime(appointment.appointmentDate),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: const Color(0xFF8B92A1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF252B3A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF252B3A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 48,
              color: const Color(0xFF8B92A1),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF8B92A1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Подтверждена':
        return const Color(0xFF00A8FF);
      case 'Завершена':
        return const Color(0xFF4CAF50);
      case 'Отменена':
        return const Color(0xFFFF6B6B);
      default:
        return const Color(0xFFFFA726);
    }
  }
}
