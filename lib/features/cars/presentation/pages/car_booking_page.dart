import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:next_trip/core/widgets/appbar.dart';
import 'package:next_trip/core/widgets/custom_button.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking.event.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking_bloc.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking_state.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';
import 'package:next_trip/features/cars/presentation/widgets/carBookingPage/booking_form_step.dart';
import 'package:next_trip/features/cars/presentation/widgets/carBookingPage/booking_summary_card.dart';
import 'package:next_trip/features/cars/presentation/widgets/carBookingPage/car_info_card.dart';
import 'package:next_trip/routes/app_routes.dart';

class CarBookingPage extends StatefulWidget {
  final CarModel car;
  final String userId;

  const CarBookingPage({super.key, required this.car, required this.userId});

  @override
  State<CarBookingPage> createState() => _CarBookingPageState();
}

class _CarBookingPageState extends State<CarBookingPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CarBookingBloc>().add(InitializeBookingForm());
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CarBookingBloc, CarBookingState>(
      listener: (context, state) {
        if (state is CarBookingSuccess) {
          _showSuccessDialog();
        } else if (state is CarBookingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: const PreferredSize(
          preferredSize: Size.fromHeight(kToolbarHeight),
          child: SafeArea(
            child: Appbar(title: 'Reservar Carro', isTransparent: false),
          ),
        ),
        body: Column(
          children: [
            _buildProgressIndicator(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentStep = index;
                  });
                },
                children: [
                  _buildDateTimeStep(),
                  _buildGuestInfoStep(),
                  _buildConfirmationStep(),
                ],
              ),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isActive = index == _currentStep;
          final isCompleted = index < _currentStep;

          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: isCompleted || isActive
                          ? Colors.green
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (index < _totalSteps - 1) const SizedBox(width: 8),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDateTimeStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selecciona fechas y horas',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Elige cuándo quieres recoger y devolver tu ${widget.car.name}',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 30),
          CarInfoCard(car: widget.car),
          const SizedBox(height: 20),
          BookingFormStep(car: widget.car, stepType: BookingStepType.dateTime),
        ],
      ),
    );
  }

  Widget _buildGuestInfoStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Información del conductor',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Completa tus datos para la reserva',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 30),
          BookingFormStep(car: widget.car, stepType: BookingStepType.guestInfo),
        ],
      ),
    );
  }

  Widget _buildConfirmationStep() {
    return BlocBuilder<CarBookingBloc, CarBookingState>(
      builder: (context, state) {
        if (state is! CarBookingFormState) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Confirma tu reserva',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Revisa los detalles antes de confirmar',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 30),
              BookingSummaryCard(
                car: widget.car,
                formState: state, 
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomNavigation() {
    return BlocBuilder<CarBookingBloc, CarBookingState>(
      builder: (context, state) {
        final isLoading = state is CarBookingLoading;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: Row(
              children: [
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isLoading ? null : _goToPreviousStep,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey[400]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      child: const Text('Anterior'),
                    ),
                  ),
                if (_currentStep > 0) const SizedBox(width: 16),
                Expanded(
                  flex: _currentStep == 0 ? 1 : 2,
                  child: CustomButton(
                    text: _getNextButtonText(),
                    onPressed: isLoading ? null : _handleNextStep,
                    isLoading: isLoading,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _getNextButtonText() {
    switch (_currentStep) {
      case 0:
        return 'Continuar';
      case 1:
        return 'Revisar';
      case 2:
        return 'Confirmar Reserva';
      default:
        return 'Continuar';
    }
  }

  void _goToPreviousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _handleNextStep() async {
    switch (_currentStep) {
      case 0:
        if (_validateDateTimeStep()) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
        break;
      case 1:
        if (_validateGuestInfoStep()) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
        break;
      case 2:
        _createBooking();
        break;
    }
  }

  bool _validateDateTimeStep() {
    final state = context.read<CarBookingBloc>().state;

    if (state is! CarBookingFormState) return false;

    final errors = <String, String>{};

    if (state.pickupDate == null) {
      errors['pickupDate'] = 'Selecciona la fecha de recogida';
    }
    if (state.returnDate == null) {
      errors['returnDate'] = 'Selecciona la fecha de devolución';
    }
    if (state.pickupTime.isEmpty) {
      errors['pickupTime'] = 'Selecciona la hora de recogida';
    }
    if (state.returnTime.isEmpty) {
      errors['returnTime'] = 'Selecciona la hora de devolución';
    }
    if (state.pickupLocation.trim().isEmpty) {
      errors['pickupLocation'] = 'Ingresa el lugar de recogida';
    }
    if (state.returnLocation.trim().isEmpty) {
      errors['returnLocation'] = 'Ingresa el lugar de devolución';
    }

    if (state.pickupDate != null && state.returnDate != null) {
      if (state.returnDate!.isBefore(state.pickupDate!)) {
        errors['returnDate'] =
            'La fecha de devolución debe ser posterior a la de recogida';
      }
    }

    if (errors.isNotEmpty) {
      _showValidationErrors(errors);
      return false;
    }

    return true;
  }

  bool _validateGuestInfoStep() {
    final state = context.read<CarBookingBloc>().state;

    if (state is! CarBookingFormState) return false;

    final errors = <String, String>{};

    if (state.guestName.trim().isEmpty) {
      errors['guestName'] = 'Ingresa tu nombre completo';
    }
    if (state.guestEmail.trim().isEmpty) {
      errors['guestEmail'] = 'Ingresa tu correo electrónico';
    } else if (!_isValidEmail(state.guestEmail)) {
      errors['guestEmail'] = 'Ingresa un correo válido';
    }
    if (state.guestPhone.trim().isEmpty) {
      errors['guestPhone'] = 'Ingresa tu teléfono';
    }
    if (state.guestLicenseNumber.trim().isEmpty) {
      errors['guestLicenseNumber'] = 'Ingresa tu número de licencia';
    }

    if (errors.isNotEmpty) {
      _showValidationErrors(errors);
      return false;
    }

    return true;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  void _showValidationErrors(Map<String, String> errors) {
    final errorMessages = errors.values.join('\n');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessages),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _createBooking() {
    final state = context.read<CarBookingBloc>().state;

    if (state is! CarBookingFormState) return;

    final pickupTimeParts = state.pickupTime.split(':');
    final returnTimeParts = state.returnTime.split(':');

    context.read<CarBookingBloc>().add(
      CreateBookingRequested(
        car: widget.car,
        userId: widget.userId,
        guestName: state.guestName,
        guestEmail: state.guestEmail,
        guestPhone: state.guestPhone,
        guestLicenseNumber: state.guestLicenseNumber,
        pickupDate: state.pickupDate!,
        returnDate: state.returnDate!,
        pickupTime: TimeOfDay(
          hour: int.parse(pickupTimeParts[0]),
          minute: int.parse(pickupTimeParts[1]),
        ),
        returnTime: TimeOfDay(
          hour: int.parse(returnTimeParts[0]),
          minute: int.parse(returnTimeParts[1]),
        ),
        pickupLocation: state.pickupLocation,
        returnLocation: state.returnLocation,
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
        title: const Text(
          '¡Reserva Confirmada!',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tu reserva para ${widget.car.name} ha sido confirmada exitosamente.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              Navigator.pushReplacementNamed(context, AppRoutes.bookings);
            },
            child: const Text('Ver mis reservas'),
          ),
        ],
      ),
    );
  }
}
