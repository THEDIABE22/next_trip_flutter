import 'package:equatable/equatable.dart';
import 'package:next_trip/features/bookings/infrastructure/models/car_booking_model.dart';

abstract class CarBookingState extends Equatable {
  const CarBookingState();

  @override
  List<Object?> get props => [];
}

class CarBookingInitial extends CarBookingState {}

class CarBookingLoading extends CarBookingState {}

class CarBookingSuccess extends CarBookingState {
  final String message;
  final CarBookingModel? booking;

  const CarBookingSuccess(this.message, {this.booking});

  @override
  List<Object?> get props => [message, booking];
}

class CarBookingError extends CarBookingState {
  final String message;

  const CarBookingError(this.message);

  @override
  List<Object?> get props => [message];
}

class CarBookingLoaded extends CarBookingState {
  final List<CarBookingModel> bookings;

  const CarBookingLoaded(this.bookings);

  @override
  List<Object?> get props => [bookings];
}

class CarBookingFormState extends CarBookingState {
  final DateTime? pickupDate;
  final DateTime? returnDate;
  final String pickupTime;
  final String returnTime;
  final String pickupLocation;
  final String returnLocation;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final String guestLicenseNumber;

  const CarBookingFormState({
    this.pickupDate,
    this.returnDate,
    this.pickupTime = '',
    this.returnTime = '',
    this.pickupLocation = 'Aeropuerto',
    this.returnLocation = 'Aeropuerto',
    this.guestName = '',
    this.guestEmail = '',
    this.guestPhone = '',
    this.guestLicenseNumber = '',
  });

  CarBookingFormState copyWith({
    DateTime? pickupDate,
    DateTime? returnDate,
    String? pickupTime,
    String? returnTime,
    String? pickupLocation,
    String? returnLocation,
    String? guestName,
    String? guestEmail,
    String? guestPhone,
    String? guestLicenseNumber,
  }) {
    return CarBookingFormState(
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
    );
  }

  @override
  List<Object?> get props => [
    pickupDate,
    returnDate,
    pickupTime,
    returnTime,
    pickupLocation,
    returnLocation,
    guestName,
    guestEmail,
    guestPhone,
    guestLicenseNumber,
  ];
}
