import 'package:flutter/material.dart';
import 'package:next_trip/features/bookings/domain/repositories/car_booking_repository.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';

class CreateBookingUseCase {
  final CarBookingRepository repository;

  CreateBookingUseCase(this.repository);

  Future<void> execute({
    required CarModel car,
    required String userId,
    required String guestName,
    required String guestEmail,
    required String guestPhone,
    required String guestLicenseNumber,
    required DateTime pickupDate,
    required DateTime returnDate,
    required TimeOfDay pickupTime,
    required TimeOfDay returnTime,
    required String pickupLocation,
    required String returnLocation,
  }) {
    return repository.createBooking(
      car: car,
      userId: userId,
      guestName: guestName,
      guestEmail: guestEmail,
      guestPhone: guestPhone,
      guestLicenseNumber: guestLicenseNumber,
      pickupDate: pickupDate,
      returnDate: returnDate,
      pickupTime: pickupTime,
      returnTime: returnTime,
      pickupLocation: pickupLocation,
      returnLocation: returnLocation,
    );
  }
}
