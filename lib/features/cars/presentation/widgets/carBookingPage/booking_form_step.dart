import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:next_trip/core/utils/form_validators.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking.event.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking_bloc.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking_state.dart';

enum BookingStepType { dateTime, guestInfo }

class BookingFormStep extends StatefulWidget {
  final CarModel car;
  final BookingStepType stepType;

  const BookingFormStep({super.key, required this.car, required this.stepType});

  @override
  State<BookingFormStep> createState() => _BookingFormStepState();
}

class _BookingFormStepState extends State<BookingFormStep> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _licenseController;
  late TextEditingController _pickupLocationController;
  late TextEditingController _returnLocationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _licenseController = TextEditingController();
    _pickupLocationController = TextEditingController(text: 'Aeropuerto');
    _returnLocationController = TextEditingController(text: 'Aeropuerto');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _licenseController.dispose();
    _pickupLocationController.dispose();
    _returnLocationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CarBookingBloc, CarBookingState>(
      buildWhen: (previous, current) => current is CarBookingFormState,
      builder: (context, state) {
        if (state is! CarBookingFormState) {
          context.read<CarBookingBloc>().add(InitializeBookingForm());
          return const Center(child: CircularProgressIndicator());
        }

        switch (widget.stepType) {
          case BookingStepType.dateTime:
            return _buildDateTimeForm(state);
          case BookingStepType.guestInfo:
            return _buildGuestInfoForm(state);
        }
      },
    );
  }

  Widget _buildDateTimeForm(CarBookingFormState state) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLocationFields(state),
          const SizedBox(height: 24),
          _buildDateFields(state),
          const SizedBox(height: 24),
          _buildTimeFields(state),
          if (_hasValidDateRange(state)) ...[
            const SizedBox(height: 24),
            _buildPricePreview(state),
          ],
        ],
      ),
    );
  }

  Widget _buildGuestInfoForm(CarBookingFormState state) {
    // Sincronizar controllers con el estado
    if (_nameController.text != state.guestName) {
      _nameController.text = state.guestName;
    }
    if (_emailController.text != state.guestEmail) {
      _emailController.text = state.guestEmail;
    }
    if (_phoneController.text != state.guestPhone) {
      _phoneController.text = state.guestPhone;
    }
    if (_licenseController.text != state.guestLicenseNumber) {
      _licenseController.text = state.guestLicenseNumber;
    }

    return Form(
      key: _formKey,
      child: Column(
        children: [
          _buildTextField(
            controller: _nameController,
            label: 'Nombre completo',
            icon: Icons.person,
            onChanged: (value) {
              context.read<CarBookingBloc>().add(UpdateGuestName(value));
            },
            validator: FormValidators.validateFullName,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _emailController,
            label: 'Email',
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            onChanged: (value) {
              context.read<CarBookingBloc>().add(UpdateGuestEmail(value));
            },
            validator: FormValidators.validateEmail,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _phoneController,
            label: 'Teléfono',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
            onChanged: (value) {
              context.read<CarBookingBloc>().add(UpdateGuestPhone(value));
            },
            validator: FormValidators.validatePhoneNumber,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _licenseController,
            label: 'Número de licencia de conducir',
            icon: Icons.credit_card,
            onChanged: (value) {
              context.read<CarBookingBloc>().add(
                UpdateGuestLicenseNumber(value),
              );
            },
            validator: (value) {
              if (value?.isEmpty ?? true) return 'Requerido';
              if (value!.trim().length < 5) return 'Mínimo 5 caracteres';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLocationFields(CarBookingFormState state) {
    // Sincronizar controllers
    if (_pickupLocationController.text != state.pickupLocation) {
      _pickupLocationController.text = state.pickupLocation;
    }
    if (_returnLocationController.text != state.returnLocation) {
      _returnLocationController.text = state.returnLocation;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ubicaciones',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        _buildTextField(
          controller: _pickupLocationController,
          label: 'Lugar de recogida',
          icon: Icons.location_on,
          onChanged: (value) {
            context.read<CarBookingBloc>().add(UpdatePickupLocation(value));
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _returnLocationController,
          label: 'Lugar de devolución',
          icon: Icons.location_on_outlined,
          onChanged: (value) {
            context.read<CarBookingBloc>().add(UpdateReturnLocation(value));
          },
        ),
      ],
    );
  }

  Widget _buildDateFields(CarBookingFormState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Fechas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDateSelector(
                label: 'Fecha de recogida',
                date: state.pickupDate,
                onTap: () => _selectPickupDate(state),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDateSelector(
                label: 'Fecha de devolución',
                date: state.returnDate,
                onTap: () => _selectReturnDate(state),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeFields(CarBookingFormState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Horas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildTimeSelector(
                label: 'Hora de recogida',
                time: state.pickupTime,
                onTap: _selectPickupTime,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTimeSelector(
                label: 'Hora de devolución',
                time: state.returnTime,
                onTap: _selectReturnTime,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPricePreview(CarBookingFormState state) {
    final days = _calculateNumberOfDays(state);
    final total = _calculateTotalPrice(state);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Duración',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text('$days días', style: const TextStyle(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total estimado',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                _formatPrice(total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    Function(String)? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey[600]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildDateSelector({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  date != null
                      ? DateFormat('dd/MM/yyyy').format(date)
                      : 'Seleccionar',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelector({
    required String label,
    required String time,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  time.isNotEmpty ? time : 'Seleccionar',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectPickupDate(CarBookingFormState state) async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          state.pickupDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      context.read<CarBookingBloc>().add(UpdatePickupDate(picked));
    }
  }

  Future<void> _selectReturnDate(CarBookingFormState state) async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          state.returnDate ?? DateTime.now().add(const Duration(days: 15)),
      firstDate: state.pickupDate ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      context.read<CarBookingBloc>().add(UpdateReturnDate(picked));
    }
  }

  Future<void> _selectPickupTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null && mounted) {
      final timeString =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      context.read<CarBookingBloc>().add(UpdatePickupTime(timeString));
    }
  }

  Future<void> _selectReturnTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked != null && mounted) {
      final timeString =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      context.read<CarBookingBloc>().add(UpdateReturnTime(timeString));
    }
  }

  bool _hasValidDateRange(CarBookingFormState state) {
    return state.pickupDate != null &&
        state.returnDate != null &&
        state.returnDate!.isAfter(state.pickupDate!);
  }

  int _calculateNumberOfDays(CarBookingFormState state) {
    if (!_hasValidDateRange(state)) return 0;
    return state.returnDate!.difference(state.pickupDate!).inDays;
  }

  double _calculateTotalPrice(CarBookingFormState state) {
    if (!_hasValidDateRange(state)) return 0.0;
    final days = _calculateNumberOfDays(state);
    final subtotal = widget.car.pricePerDay * days;
    return subtotal + (subtotal * 0.19) + (subtotal * 0.10);
  }

  String _formatPrice(double price) {
    return '\$${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  }
}
