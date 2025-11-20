import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:next_trip/features/cars/infrastructure/models/car_model.dart';

abstract class CarBookingEvent extends Equatable {
  const CarBookingEvent();

  @override
  List<Object?> get props => [];
}

class CreateBookingRequested extends CarBookingEvent {
  final CarModel car;
  final String userId;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final String guestLicenseNumber;
  final DateTime pickupDate;
  final DateTime returnDate;
  final TimeOfDay pickupTime;
  final TimeOfDay returnTime;
  final String pickupLocation;
  final String returnLocation;

  const CreateBookingRequested({
    required this.car,
    required this.userId,
    required this.guestName,
    required this.guestEmail,
    required this.guestPhone,
    required this.guestLicenseNumber,
    required this.pickupDate,
    required this.returnDate,
    required this.pickupTime,
    required this.returnTime,
    required this.pickupLocation,
    required this.returnLocation,
  });

  @override
  List<Object?> get props => [
    car,
    userId,
    guestName,
    guestEmail,
    guestPhone,
    guestLicenseNumber,
    pickupDate,
    returnDate,
    pickupTime,
    returnTime,
    pickupLocation,
    returnLocation,
  ];
}

class GetUserCarBookingsRequested extends CarBookingEvent {
  final String userId;

  const GetUserCarBookingsRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class CancelBookingRequested extends CarBookingEvent {
  final String id;

  const CancelBookingRequested({required this.id});

  @override
  List<Object?> get props => [id];
}

class InitializeBookingForm extends CarBookingEvent {}

class UpdatePickupDate extends CarBookingEvent {
  final DateTime date;
  const UpdatePickupDate(this.date);

  @override
  List<Object?> get props => [date];
}

class UpdateReturnDate extends CarBookingEvent {
  final DateTime date;
  const UpdateReturnDate(this.date);

  @override
  List<Object?> get props => [date];
}

class UpdatePickupTime extends CarBookingEvent {
  final String time;
  const UpdatePickupTime(this.time);

  @override
  List<Object?> get props => [time];
}

class UpdateReturnTime extends CarBookingEvent {
  final String time;
  const UpdateReturnTime(this.time);

  @override
  List<Object?> get props => [time];
}

class UpdatePickupLocation extends CarBookingEvent {
  final String location;
  const UpdatePickupLocation(this.location);

  @override
  List<Object?> get props => [location];
}

class UpdateReturnLocation extends CarBookingEvent {
  final String location;
  const UpdateReturnLocation(this.location);

  @override
  List<Object?> get props => [location];
}

class UpdateGuestName extends CarBookingEvent {
  final String name;
  const UpdateGuestName(this.name);

  @override
  List<Object?> get props => [name];
}

class UpdateGuestEmail extends CarBookingEvent {
  final String email;
  const UpdateGuestEmail(this.email);

  @override
  List<Object?> get props => [email];
}

class UpdateGuestPhone extends CarBookingEvent {
  final String phone;
  const UpdateGuestPhone(this.phone);

  @override
  List<Object?> get props => [phone];
}

class UpdateGuestLicenseNumber extends CarBookingEvent {
  final String licenseNumber;
  const UpdateGuestLicenseNumber(this.licenseNumber);

  @override
  List<Object?> get props => [licenseNumber];
}
