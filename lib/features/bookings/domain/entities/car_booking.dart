import 'package:flutter/material.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';

enum BookingStatus { confirmed, cancelled, completed, inProgress }

class CarBooking {
  final String id;
  final String userId;
  final String carId;
  final CarModel carDetails;
  final DateTime pickupDate;
  final DateTime returnDate;
  final TimeOfDay pickupTime;
  final TimeOfDay returnTime;
  final String pickupLocation;
  final String returnLocation;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final String guestLicenseNumber;
  final int numberOfDays;
  final double subtotal;
  final double taxes;
  final double insuranceFee;
  final double totalPrice;
  final String currency;
  final BookingStatus status;
  final DateTime bookingDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  CarBooking({
    required this.id,
    required this.userId,
    required this.carId,
    required this.carDetails,
    required this.pickupDate,
    required this.returnDate,
    required this.pickupTime,
    required this.returnTime,
    required this.pickupLocation,
    required this.returnLocation,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.guestLicenseNumber,
    required this.numberOfDays,
    required this.subtotal,
    required this.taxes,
    required this.insuranceFee,
    required this.totalPrice,
    this.currency = 'COP',
    this.status = BookingStatus.confirmed,
    DateTime? bookingDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isActive = true,
  }) : bookingDate = bookingDate ?? DateTime.now(),
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  CarBooking copyWith({
    String? id,
    String? userId,
    String? carId,
    CarModel? carDetails,
    DateTime? pickupDate,
    DateTime? returnDate,
    TimeOfDay? pickupTime,
    TimeOfDay? returnTime,
    String? pickupLocation,
    String? returnLocation,
    String? guestName,
    String? guestEmail,
    String? guestPhone,
    String? guestLicenseNumber,
    int? numberOfDays,
    double? subtotal,
    double? taxes,
    double? insuranceFee,
    double? totalPrice,
    String? currency,
    BookingStatus? status,
    DateTime? bookingDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return CarBooking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      carId: carId ?? this.carId,
      carDetails: carDetails ?? this.carDetails,
      pickupDate: pickupDate ?? this.pickupDate,
      returnDate: returnDate ?? this.returnDate,
      pickupTime: pickupTime ?? this.pickupTime,
      returnTime: returnTime ?? this.returnTime,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      returnLocation: returnLocation ?? this.returnLocation,
      guestName: guestName ?? this.guestName,
      guestEmail: guestEmail ?? this.guestEmail,
      guestPhone: guestPhone ?? this.guestPhone,
      guestLicenseNumber: guestLicenseNumber ?? this.guestLicenseNumber,
      numberOfDays: numberOfDays ?? this.numberOfDays,
      subtotal: subtotal ?? this.subtotal,
      taxes: taxes ?? this.taxes,
      insuranceFee: insuranceFee ?? this.insuranceFee,
      totalPrice: totalPrice ?? this.totalPrice,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      bookingDate: bookingDate ?? this.bookingDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
