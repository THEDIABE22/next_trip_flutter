import 'package:flutter/material.dart';
import 'package:next_trip/features/bookings/domain/entities/car_booking.dart';
import 'package:next_trip/features/bookings/domain/repositories/car_booking_repository.dart';
import 'package:next_trip/features/bookings/infrastructure/datasources/car_booking_remote_datasource.dart';
import 'package:next_trip/features/bookings/infrastructure/models/car_booking_model.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';

class CarBookingRepositoryImpl implements CarBookingRepository {
  final CarBookingRemoteDataSource remoteDataSource;

  CarBookingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> cancelBooking({required String id}) =>
      remoteDataSource.cancelBooking(id: id);

  @override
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
  }) => remoteDataSource.createBooking(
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

  @override
  Future<List<CarBookingModel>> getBookingsByUser({required String userId}) =>
      remoteDataSource.getBookingsByUser(userId: userId);
}
