import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:next_trip/features/bookings/domain/entities/car_booking.dart';
import 'package:next_trip/features/bookings/domain/repositories/car_booking_repository.dart';
import 'package:next_trip/features/bookings/infrastructure/models/car_booking_model.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';

class CarBookingRemoteDataSource implements CarBookingRepository {
  final FirebaseFirestore firestore;

  CarBookingRemoteDataSource({FirebaseFirestore? firestore})
    : firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> cancelBooking({required String id}) async {
    try {
      await firestore.collection('car_bookings').doc(id).update({
        'status': BookingStatus.cancelled.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error cancelling booking: $e');
    }
  }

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
  }) async {
    try {
      if (returnDate.isBefore(pickupDate) ||
          returnDate.isAtSameMomentAs(pickupDate)) {
        throw Exception(
          'La fecha de devolución debe ser posterior a la de recogida',
        );
      }

      final isAvailable = await _checkCarAvailability(
        car.id,
        pickupDate,
        returnDate,
      );
      if (!isAvailable) {
        throw Exception(
          'El carro no está disponible en las fechas seleccionadas',
        );
      }

      final bookingData = CarBookingModel.fromCar(
        id: '',
        userId: userId,
        car: car,
        pickupDate: pickupDate,
        returnDate: returnDate,
        pickupTime: pickupTime,
        returnTime: returnTime,
        pickupLocation: pickupLocation,
        returnLocation: returnLocation,
        guestName: guestName,
        guestEmail: guestEmail,
        guestPhone: guestPhone,
        guestLicenseNumber: guestLicenseNumber,
      );

      final docRef = await firestore
          .collection('car_bookings')
          .add(bookingData.toMap());

      final createdDoc = await docRef.get();
      return CarBookingModel.fromMap(
        docRef.id,
        createdDoc.data() as Map<String, dynamic>,
      );
    } catch (e) {
      throw Exception('Error creating car booking: $e');
    }
  }

  @override
  Future<List<CarBookingModel>> getBookingsByUser({required String userId}) async {
    try {
      final QuerySnapshot snapshot = await firestore
          .collection('car_bookings')
          .where('userId', isEqualTo: userId)
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return CarBookingModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    } catch (e) {
      throw Exception('Error fetching user bookings: $e');
    }
  }

  Future<bool> _checkCarAvailability(
    String carId,
    DateTime pickupDate,
    DateTime returnDate,
  ) async {
    try {
      final QuerySnapshot conflictingBookings = await firestore
          .collection('car_bookings')
          .where('carId', isEqualTo: carId)
          .where('isActive', isEqualTo: true)
          .where(
            'status',
            whereIn: [
              BookingStatus.confirmed.name,
              BookingStatus.inProgress.name,
            ],
          )
          .get();

      for (var doc in conflictingBookings.docs) {
        final booking = CarBookingModel.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );

        if (pickupDate.isBefore(booking.returnDate) &&
            returnDate.isAfter(booking.pickupDate)) {
          return false;
        }
      }

      return true;
    } catch (e) {
      throw Exception('Error checking car availability: $e');
    }
  }
}
