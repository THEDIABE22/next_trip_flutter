import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:next_trip/features/bookings/domain/entities/car_booking.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';

class CarBookingModel extends CarBooking {
  CarBookingModel({
    required super.id,
    required super.userId,
    required super.carId,
    required super.carDetails,
    required super.pickupDate,
    required super.returnDate,
    required super.pickupTime,
    required super.returnTime,
    required super.pickupLocation,
    required super.returnLocation,
    required super.guestName,
    required super.guestEmail,
    required super.guestPhone,
    required super.guestLicenseNumber,
    required super.numberOfDays,
    required super.subtotal,
    required super.taxes,
    required super.insuranceFee,
    required super.totalPrice,
    super.currency,
    super.status,
    super.bookingDate,
    super.isActive,
    super.createdAt,
    super.updatedAt,
  });

  bool get canBeCancelled {
    return (status == BookingStatus.confirmed ||
            status == BookingStatus.inProgress) &&
        pickupDate.isAfter(DateTime.now().add(const Duration(hours: 24)));
  }

  String get statusDisplayText {
    switch (status) {
      case BookingStatus.confirmed:
        return 'Confirmada';
      case BookingStatus.cancelled:
        return 'Cancelada';
      case BookingStatus.completed:
        return 'Completada';
      case BookingStatus.inProgress:
        return 'En progreso';
    }
  }

  String get durationText {
    if (numberOfDays == 1) {
      return '1 día';
    } else {
      return '$numberOfDays días';
    }
  }

  String get dateRange {
    return '${DateFormat('dd/MM/yyyy').format(pickupDate)} - ${DateFormat('dd/MM/yyyy').format(returnDate)}';
  }

  String get timeRange {
    return '${pickupTime.hour.toString().padLeft(2, '0')}:${pickupTime.minute.toString().padLeft(2, '0')} - ${returnTime.hour.toString().padLeft(2, '0')}:${returnTime.minute.toString().padLeft(2, '0')}';
  }

  String get formattedTotalPrice {
    return '\$${totalPrice.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  String get pickupTimeFormatted {
    return '${pickupTime.hour.toString().padLeft(2, '0')}:${pickupTime.minute.toString().padLeft(2, '0')}';
  }

  String get returnTimeFormatted {
    return '${returnTime.hour.toString().padLeft(2, '0')}:${returnTime.minute.toString().padLeft(2, '0')}';
  }

  String get formattedSubtotal {
    return '\$${subtotal.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  String get formattedTaxes {
    return '\$${taxes.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  String get formattedInsurance {
    return '\$${insuranceFee.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'carId': carId,
      'car_details': carDetails.toMap(),
      'pickupDate': Timestamp.fromDate(pickupDate),
      'returnDate': Timestamp.fromDate(returnDate),
      'pickupHour': pickupTime.hour,
      'pickupMinute': pickupTime.minute,
      'returnHour': returnTime.hour,
      'returnMinute': returnTime.minute,
      'pickupLocation': pickupLocation,
      'returnLocation': returnLocation,
      'guestName': guestName,
      'guestEmail': guestEmail,
      'guestPhone': guestPhone,
      'guestLicenseNumber': guestLicenseNumber,
      'numberOfDays': numberOfDays,
      'subtotal': subtotal,
      'taxes': taxes,
      'insuranceFee': insuranceFee,
      'totalPrice': totalPrice,
      'currency': currency,
      'status': status.name,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
    };
  }

  factory CarBookingModel.fromCar({
    required String id,
    required String userId,
    required CarModel car,
    required DateTime pickupDate,
    required DateTime returnDate,
    required TimeOfDay pickupTime,
    required TimeOfDay returnTime,
    required String pickupLocation,
    required String returnLocation,
    required String guestName,
    required String guestEmail,
    required String guestPhone,
    required String guestLicenseNumber,
  }) {
    final numberOfDays = returnDate.difference(pickupDate).inDays;
    final subtotal = car.pricePerDay * numberOfDays;
    final taxes = subtotal * 0.19; // IVA del 19%
    final insuranceFee = subtotal * 0.10; // Seguro del 10%
    final totalPrice = subtotal + taxes + insuranceFee;

    return CarBookingModel(
      id: id,
      userId: userId,
      carId: car.id,
      carDetails: car,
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
      numberOfDays: numberOfDays,
      subtotal: subtotal,
      taxes: taxes,
      insuranceFee: insuranceFee,
      totalPrice: totalPrice,
    );
  }

  factory CarBookingModel.fromMap(String id, Map<String, dynamic> map) {
    return CarBookingModel(
      id: id,
      userId: map['userId'] ?? '',
      carId: map['carId'] ?? '',
      carDetails: CarModel.fromMap(
        map['carId'] ?? '',
        map['car_details'] as Map<String, dynamic>? ?? {},
      ),
      pickupDate: (map['pickupDate'] as Timestamp).toDate(),
      returnDate: (map['returnDate'] as Timestamp).toDate(),
      pickupTime: TimeOfDay(
        hour: map['pickupHour'] ?? 10,
        minute: map['pickupMinute'] ?? 0,
      ),
      returnTime: TimeOfDay(
        hour: map['returnHour'] ?? 10,
        minute: map['returnMinute'] ?? 0,
      ),
      pickupLocation: map['pickupLocation'] ?? '',
      returnLocation: map['returnLocation'] ?? '',
      guestName: map['guestName'] ?? '',
      guestEmail: map['guestEmail'] ?? '',
      guestPhone: map['guestPhone'] ?? '',
      guestLicenseNumber: map['guestLicenseNumber'] ?? '',
      numberOfDays: map['numberOfDays'] ?? 0,
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      taxes: (map['taxes'] ?? 0).toDouble(),
      insuranceFee: (map['insuranceFee'] ?? 0).toDouble(),
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'COP',
      status: BookingStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BookingStatus.confirmed,
      ),
      bookingDate:
          (map['bookingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: map['isActive'] ?? true,
    );
  }

  factory CarBookingModel.fromEntity(CarBooking booking) {
    return CarBookingModel(
      id: booking.id,
      userId: booking.userId,
      carId: booking.carId,
      carDetails: booking.carDetails,
      pickupDate: booking.pickupDate,
      returnDate: booking.returnDate,
      pickupTime: booking.pickupTime,
      returnTime: booking.returnTime,
      pickupLocation: booking.pickupLocation,
      returnLocation: booking.returnLocation,
      guestName: booking.guestName,
      guestEmail: booking.guestEmail,
      guestPhone: booking.guestPhone,
      guestLicenseNumber: booking.guestLicenseNumber,
      numberOfDays: booking.numberOfDays,
      subtotal: booking.subtotal,
      taxes: booking.taxes,
      insuranceFee: booking.insuranceFee,
      totalPrice: booking.totalPrice,
      currency: booking.currency,
      status: booking.status,
      bookingDate: booking.bookingDate,
      createdAt: booking.createdAt,
      updatedAt: booking.updatedAt,
      isActive: booking.isActive,
    );
  }
}
