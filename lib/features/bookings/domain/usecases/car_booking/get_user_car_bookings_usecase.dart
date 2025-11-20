import 'package:next_trip/features/bookings/domain/repositories/car_booking_repository.dart';
import 'package:next_trip/features/bookings/infrastructure/models/car_booking_model.dart';

class GetUserCarBookingsUseCase {
  final CarBookingRepository repository;

  GetUserCarBookingsUseCase(this.repository);

  Future<List<CarBookingModel>> execute({required String userId}) {
    return repository.getBookingsByUser(userId: userId);
  }
}
