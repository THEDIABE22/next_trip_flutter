import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking.event.dart';
import 'package:next_trip/features/bookings/application/bloc/car_booking/car_booking_state.dart';
import 'package:next_trip/features/bookings/domain/usecases/car_booking/cancel_booking_usecase.dart';
import 'package:next_trip/features/bookings/domain/usecases/car_booking/create_booking_usecase.dart';
import 'package:next_trip/features/bookings/domain/usecases/car_booking/get_user_car_bookings_usecase.dart';

class CarBookingBloc extends Bloc<CarBookingEvent, CarBookingState> {
  final CreateBookingUseCase createBookingUseCase;
  final GetUserCarBookingsUseCase getUserCarBookingsUseCase;
  final CancelBookingUseCase cancelBookingUseCase;

  CarBookingBloc({
    required this.createBookingUseCase,
    required this.getUserCarBookingsUseCase,
    required this.cancelBookingUseCase,
  }) : super(CarBookingInitial()) {
    on<CreateBookingRequested>(_onCreateBookingRequested);
    on<GetUserCarBookingsRequested>(_onGetUserCarBookingsRequested);
    on<CancelBookingRequested>(_onCancelBookingRequested);
    on<InitializeBookingForm>(_onInitializeBookingForm);
    on<UpdatePickupDate>(_onUpdatePickupDate);
    on<UpdateReturnDate>(_onUpdateReturnDate);
    on<UpdatePickupTime>(_onUpdatePickupTime);
    on<UpdateReturnTime>(_onUpdateReturnTime);
    on<UpdatePickupLocation>(_onUpdatePickupLocation);
    on<UpdateReturnLocation>(_onUpdateReturnLocation);
    on<UpdateGuestName>(_onUpdateGuestName);
    on<UpdateGuestEmail>(_onUpdateGuestEmail);
    on<UpdateGuestPhone>(_onUpdateGuestPhone);
    on<UpdateGuestLicenseNumber>(_onUpdateGuestLicenseNumber);
  }

  void _onInitializeBookingForm(
    InitializeBookingForm event,
    Emitter<CarBookingState> emit,
  ) {
    emit(const CarBookingFormState());
  }

  void _onUpdatePickupDate(
    UpdatePickupDate event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(pickupDate: event.date));
    }
  }

  void _onUpdateReturnDate(
    UpdateReturnDate event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(returnDate: event.date));
    }
  }

  void _onUpdatePickupTime(
    UpdatePickupTime event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(pickupTime: event.time));
    }
  }

  void _onUpdateReturnTime(
    UpdateReturnTime event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(returnTime: event.time));
    }
  }

  void _onUpdatePickupLocation(
    UpdatePickupLocation event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(pickupLocation: event.location));
    }
  }

  void _onUpdateReturnLocation(
    UpdateReturnLocation event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(returnLocation: event.location));
    }
  }

  void _onUpdateGuestName(
    UpdateGuestName event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(guestName: event.name));
    }
  }

  void _onUpdateGuestEmail(
    UpdateGuestEmail event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(guestEmail: event.email));
    }
  }

  void _onUpdateGuestPhone(
    UpdateGuestPhone event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(guestPhone: event.phone));
    }
  }

  void _onUpdateGuestLicenseNumber(
    UpdateGuestLicenseNumber event,
    Emitter<CarBookingState> emit,
  ) {
    if (state is CarBookingFormState) {
      final currentState = state as CarBookingFormState;
      emit(currentState.copyWith(guestLicenseNumber: event.licenseNumber));
    }
  }

  Future<void> _onCreateBookingRequested(
    CreateBookingRequested event,
    Emitter<CarBookingState> emit,
  ) async {
    emit(CarBookingLoading());

    try {
      await createBookingUseCase.execute(
        car: event.car,
        userId: event.userId,
        guestName: event.guestName,
        guestEmail: event.guestEmail,
        guestPhone: event.guestPhone,
        guestLicenseNumber: event.guestLicenseNumber,
        pickupDate: event.pickupDate,
        returnDate: event.returnDate,
        pickupTime: event.pickupTime,
        returnTime: event.returnTime,
        pickupLocation: event.pickupLocation,
        returnLocation: event.returnLocation,
      );

      emit(const CarBookingSuccess('Reserva creada exitosamente!'));
    } catch (e) {
      emit(CarBookingError(e.toString()));
    }
  }

  Future<void> _onGetUserCarBookingsRequested(
    GetUserCarBookingsRequested event,
    Emitter<CarBookingState> emit,
  ) async {
    emit(CarBookingLoading());

    try {
      final cars = await getUserCarBookingsUseCase.execute(
        userId: event.userId,
      );

      emit(CarBookingLoaded(cars));
    } catch (e) {
      emit(CarBookingError(e.toString()));
    }
  }

  Future<void> _onCancelBookingRequested(
    CancelBookingRequested event,
    Emitter<CarBookingState> emit,
  ) async {
    emit(CarBookingLoading());

    try {
      await cancelBookingUseCase.execute(id: event.id);

      emit(const CarBookingSuccess('Reserva cancelada exitosamente!'));
    } catch (e) {
      emit(CarBookingError(e.toString()));
    }
  }
}
