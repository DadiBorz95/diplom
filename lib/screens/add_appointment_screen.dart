import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/index.dart';
import '../providers/index.dart';
import '../utils/index.dart';

class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({Key? key}) : super(key: key);

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late ClientProvider _clientProvider;
  late VehicleProvider _vehicleProvider;
  late ServiceProvider _serviceProvider;
  late AppointmentProvider _appointmentProvider;

  Client? _selectedClient;
  Vehicle? _selectedVehicle;
  ServiceType? _selectedService;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  double _totalCost = 0.0;

  @override
  void initState() {
    super.initState();
    _clientProvider = context.read<ClientProvider>();
    _vehicleProvider = context.read<VehicleProvider>();
    _serviceProvider = context.read<ServiceProvider>();
    _appointmentProvider = context.read<AppointmentProvider>();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    await _clientProvider.loadClients();
    if (mounted) {
      await _serviceProvider.loadServices();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Новая запись'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('Информация о клиенте'),
                const SizedBox(height: 12),
                Consumer<ClientProvider>(
                  builder: (context, clientProvider, _) {
                    return _buildFormField(
                      child: DropdownButtonFormField<Client>(
                        isExpanded: true,
                        hint: const Text('Выберите клиента'),
                        value: _selectedClient,
                        items: clientProvider.clients
                            .map((client) => DropdownMenuItem(
                                  value: client,
                                  child: Text(client.name),
                                ))
                            .toList(),
                        onChanged: (client) {
                          setState(() {
                            _selectedClient = client;
                            _selectedVehicle = null;
                          });
                          if (client != null) {
                            _vehicleProvider.loadClientVehicles(client.id!);
                          }
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Пожалуйста, выберите клиента';
                          }
                          return null;
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _buildSectionHeader('Выбор автомобиля'),
                const SizedBox(height: 12),
                Consumer<VehicleProvider>(
                  builder: (context, vehicleProvider, _) {
                    return _buildFormField(
                      child: DropdownButtonFormField<Vehicle>(
                        isExpanded: true,
                        hint: const Text('Выберите автомобиль'),
                        value: _selectedVehicle,
                        items: vehicleProvider.vehicles
                            .map((vehicle) => DropdownMenuItem(
                                  value: vehicle,
                                  child: Text(
                                      '${vehicle.brand} ${vehicle.model}'),
                                ))
                            .toList(),
                        onChanged: (vehicle) {
                          setState(() {
                            _selectedVehicle = vehicle;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Пожалуйста, выберите автомобиль';
                          }
                          return null;
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _buildSectionHeader('Выбор услуги'),
                const SizedBox(height: 12),
                Consumer<ServiceProvider>(
                  builder: (context, serviceProvider, _) {
                    return _buildFormField(
                      child: DropdownButtonFormField<ServiceType>(
                        isExpanded: true,
                        hint: const Text('Выберите услугу'),
                        value: _selectedService,
                        items: serviceProvider.services
                            .map((service) => DropdownMenuItem(
                                  value: service,
                                  child: Text(service.name),
                                ))
                            .toList(),
                        onChanged: (service) {
                          setState(() {
                            _selectedService = service;
                            _totalCost = service?.price ?? 0.0;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Пожалуйста, выберите услугу';
                          }
                          return null;
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _buildSectionHeader('Дата и время'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildFormField(
                        child: GestureDetector(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now()
                                  .add(const Duration(days: 365)),
                            );
                            if (date != null) {
                              setState(() {
                                _selectedDate = date;
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Дата',
                              prefixIcon:
                                  const Icon(Icons.calendar_today_rounded),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                            ),
                            child: Text(
                              DateFormatUtil.formatDate(_selectedDate),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildFormField(
                        child: GestureDetector(
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _selectedTime,
                            );
                            if (time != null) {
                              setState(() {
                                _selectedTime = time;
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Время',
                              prefixIcon:
                                  const Icon(Icons.access_time_rounded),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE0E0E0),
                                ),
                              ),
                            ),
                            child: Text(
                              DateFormatUtil.formatTime(
                                DateTime(
                                  _selectedDate.year,
                                  _selectedDate.month,
                                  _selectedDate.day,
                                  _selectedTime.hour,
                                  _selectedTime.minute,
                                ),
                              ),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Стоимость
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF16A34A),
                        const Color(0xFF16A34A).withAlpha((255 * 0.8).toInt()),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF16A34A).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Стоимость услуги',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4),
                        ],
                      ),
                      Text(
                        CurrencyFormatUtil.formatCurrency(_totalCost),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _submitForm,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text(
                      'Создать запись',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildFormField({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final appointmentDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final appointment = Appointment(
        clientId: _selectedClient!.id!,
        vehicleId: _selectedVehicle!.id!,
        serviceId: _selectedService!.id!,
        appointmentDate: appointmentDate,
        totalCost: _totalCost,
        status: AppointmentStatus.pending,
      );

      _appointmentProvider.addAppointment(appointment);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Запись успешно созданаеа')),
      );
      
      Navigator.pop(context);
    }
  }
}
