import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:next_trip/core/constants/app_constants_colors.dart';
import 'package:next_trip/core/widgets/appbar.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking.event.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking_bloc.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking_state.dart';
import 'package:next_trip/features/bookings/domain/entities/car_booking.dart';
import 'package:next_trip/features/bookings/infrastructure/models/car_booking_model.dart';

class BookingDetailsCar extends StatefulWidget {
  final CarBookingModel booking;

  const BookingDetailsCar({super.key, required this.booking});

  @override
  State<BookingDetailsCar> createState() => _BookingDetailsCarState();
}

class _BookingDetailsCarState extends State<BookingDetailsCar> {
  Color _getStatusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.completed:
        return const Color(0xFF4CAF50);
      case BookingStatus.cancelled:
        return const Color(0xFFF44336);
      case BookingStatus.inProgress:
        return const Color(0xFFFF9800);
      case BookingStatus.confirmed:
        return const Color(0xFF2196F3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final statusColor = _getStatusColor(booking.status);

    return BlocListener<CarBookingBloc, CarBookingState>(
      listener: (context, state) {
        if (state is CarBookingSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Reserva cancelada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pop(context);
        }

        if (state is CarBookingError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error, intenta más tarde!'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: Appbar(title: 'Detalles de la reserva'),
        body: Container(
          width: double.infinity,
          decoration: AppConstantsColors.radialBackground,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F3F3),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                    border: Border(bottom: BorderSide(width: 1)),
                  ),
                  width: double.infinity,
                  child: Column(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/logo-app-black.webp',
                            width: 60,
                            height: 60,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "NEXTRIP",
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(
                        booking.carDetails.name,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                // Info del carro y reserva
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F3F3),
                    border: Border(bottom: BorderSide(width: 1)),
                  ),
                  width: double.infinity,
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Estado:',
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 7,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: statusColor.withValues(alpha: 0.2),
                          ),
                          child: Text(
                            booking.statusDisplayText,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        'Modelo:',
                        Text(
                          booking.carDetails.category,
                          style: const TextStyle(
                            color: Color(0xFF000000),
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        'Fecha:',
                        Text(
                          booking.dateRange,
                          style: const TextStyle(
                            color: Color(0xFF000000),
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        'Duración:',
                        Text(
                          booking.durationText,
                          style: const TextStyle(
                            color: Color(0xFF000000),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Info del huésped
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F3F3),
                    border: Border(bottom: BorderSide(width: 1)),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow('Nombre:', Text(booking.guestName)),
                      const SizedBox(height: 10),
                      _buildInfoRow('Email:', Text(booking.guestEmail)),
                      const SizedBox(height: 10),
                      _buildInfoRow('Teléfono:', Text(booking.guestPhone)),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        'Licencia:',
                        Text(booking.guestLicenseNumber),
                      ),
                    ],
                  ),
                ),

                // Recogida / Devolución
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F3F3),
                    border: Border(bottom: BorderSide(width: 1)),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Recogida:',
                        Expanded(
                          child: Text(
                            booking.pickupLocation,
                            textAlign: TextAlign.end,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow('Hora:', Text(booking.pickupTimeFormatted)),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        'Devolución:',
                        Expanded(
                          child: Text(
                            booking.returnLocation,
                            textAlign: TextAlign.end,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow('Hora:', Text(booking.returnTimeFormatted)),
                    ],
                  ),
                ),

                // Precios
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F3F3),
                    border: Border(bottom: BorderSide(width: 1)),
                  ),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Subtotal:',
                        Text(booking.formattedSubtotal),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        'Impuestos (19%):',
                        Text(booking.formattedTaxes),
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow(
                        'Seguro (10%):',
                        Text(booking.formattedInsurance),
                      ),
                    ],
                  ),
                ),

                // Total final
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF6F3F3),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(15),
                      bottomRight: Radius.circular(15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total:",
                        style: TextStyle(
                          color: Color(0xFF000000),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "${booking.formattedTotalPrice} COP",
                        style: const TextStyle(
                          color: Color(0xFF000000),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                _buildActionButtons(booking),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, Widget valueWidget) {
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEFECEC))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Color(0xFF8F8F8F), fontSize: 12),
          ),
          valueWidget,
        ],
      ),
    );
  }

  Widget _buildActionButtons(CarBookingModel booking) {
    if (booking.status == BookingStatus.confirmed && booking.canBeCancelled) {
      return BlocBuilder<CarBookingBloc, CarBookingState>(
        builder: (context, state) {
          final isLoading = state is CarBookingLoading;

          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _cancelBooking(booking.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Text(
                      'Cancelar Reserva',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }

  Future<void> _cancelBooking(String bookingId) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Reserva'),
        content: const Text(
          '¿Estás seguro de que quieres cancelar esta reserva?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<CarBookingBloc>().add(CancelBookingRequested(id: bookingId));
    }
  }
}
