import 'package:next_trip/features/bookings/domain/repositories/car_booking_repository.dart';

class CancelBookingUseCase {
  final CarBookingRepository repository;

  CancelBookingUseCase(this.repository);

  Future<void> execute({required String id}) {
    return repository.cancelBooking(id: id);
  }
}
