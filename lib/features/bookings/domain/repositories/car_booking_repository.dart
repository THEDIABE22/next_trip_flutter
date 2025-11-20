import 'package:flutter/material.dart';
import 'package:next_trip/features/bookings/domain/entities/car_booking.dart';
import 'package:next_trip/features/bookings/infrastructure/models/car_booking_model.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';

abstract class CarBookingRepository {
  Future<CarBooking> createBooking({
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
  });

  Future<List<CarBookingModel>> getBookingsByUser({required String userId});

  Future<void> cancelBooking({required String id});
}
