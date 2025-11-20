import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking_state.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';

class BookingSummaryCard extends StatelessWidget {
  final CarModel car;
  final CarBookingFormState formState;

  const BookingSummaryCard({
    super.key,
    required this.car,
    required this.formState,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildCarSummary(),
        const SizedBox(height: 16),
        _buildDatesSummary(),
        const SizedBox(height: 16),
        _buildGuestSummary(),
        const SizedBox(height: 16),
        _buildPricingSummary(),
      ],
    );
  }

  Widget _buildCarSummary() {
    return _buildSummaryCard(
      title: 'Vehículo',
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/carro.webp',
              width: 60,
              height: 45,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  car.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  car.category,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            car.formattedPrice,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatesSummary() {
    final numberOfDays = _calculateNumberOfDays();

    return _buildSummaryCard(
      title: 'Fechas y ubicación',
      child: Column(
        children: [
          _buildSummaryRow(
            'Recogida',
            '${_formatDate(formState.pickupDate)} - ${formState.pickupTime}',
          ),
          const SizedBox(height: 8),
          _buildSummaryRow('Lugar', formState.pickupLocation),
          const Divider(height: 16),
          _buildSummaryRow(
            'Devolución',
            '${_formatDate(formState.returnDate)} - ${formState.returnTime}',
          ),
          const SizedBox(height: 8),
          _buildSummaryRow('Lugar', formState.returnLocation),
          const Divider(height: 16),
          _buildSummaryRow('Duración', '$numberOfDays días', isHighlight: true),
        ],
      ),
    );
  }

  Widget _buildGuestSummary() {
    return _buildSummaryCard(
      title: 'Conductor principal',
      child: Column(
        children: [
          _buildSummaryRow('Nombre', formState.guestName),
          const SizedBox(height: 8),
          _buildSummaryRow('Email', formState.guestEmail),
          const SizedBox(height: 8),
          _buildSummaryRow('Teléfono', formState.guestPhone),
          const SizedBox(height: 8),
          _buildSummaryRow('Licencia', formState.guestLicenseNumber),
        ],
      ),
    );
  }

  Widget _buildPricingSummary() {
    final days = _calculateNumberOfDays();
    final subtotal = car.pricePerDay * days;
    final taxes = subtotal * 0.19;
    final insurance = subtotal * 0.10;
    final total = subtotal + taxes + insurance;

    return _buildSummaryCard(
      title: 'Resumen de precios',
      child: Column(
        children: [
          _buildPriceRow('Subtotal ($days días)', _formatPrice(subtotal)),
          const SizedBox(height: 8),
          _buildPriceRow('Impuestos (19%)', _formatPrice(taxes)),
          const SizedBox(height: 8),
          _buildPriceRow('Seguro (10%)', _formatPrice(insurance)),
          const Divider(height: 16),
          _buildPriceRow('Total', _formatPrice(total), isTotal: true),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isHighlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
              color: isHighlight ? Colors.green : Colors.black,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.black : Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isTotal ? Colors.green : Colors.black,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'No seleccionada';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  int _calculateNumberOfDays() {
    if (formState.pickupDate == null || formState.returnDate == null) return 0;
    if (!formState.returnDate!.isAfter(formState.pickupDate!)) return 0;
    return formState.returnDate!.difference(formState.pickupDate!).inDays;
  }

  String _formatPrice(double price) {
    return '\$${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }
}
