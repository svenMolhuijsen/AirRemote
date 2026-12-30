import 'dart:async';

import 'package:air_remote/features/pairing/domain/usecases/make_phone_visible.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

class VisibilityState extends Equatable {
  const new({this.name, this.left = Duration.zero, this.refused = false});

  /// The name laptops see the phone under, while it is visible.
  final String? name;

  /// How much longer the phone stays visible.
  final Duration left;

  /// The user did not allow the phone to be visible.
  final bool refused;

  bool get visible => name != null && left > Duration.zero;

  @override
  List<Object?> get props => [name, left, refused];
}

/// Lets a laptop or TV find the phone, for [VisibilityCubit.duration], and
/// counts down while it can.
class VisibilityCubit extends Cubit<VisibilityState> {
  new({required this._makePhoneVisible}) : super(const VisibilityState());

  final MakePhoneVisible _makePhoneVisible;
  Timer? _tick;

  /// As long as Android keeps the phone visible (`VISIBLE_SECONDS`).
  static const duration = Duration(seconds: 120);

  Future<void> makeVisible() async {
    try {
      final name = await _makePhoneVisible();
      emit(VisibilityState(name: name, left: duration));
      _tick?.cancel();
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        final left = state.left - const Duration(seconds: 1);
        if (left <= Duration.zero) stop();
        if (left > Duration.zero) emit(VisibilityState(name: name, left: left));
      });
    } on Object {
      emit(const VisibilityState(refused: true));
    }
  }

  /// Stops the countdown; Android ends the visibility by itself.
  void stop() {
    _tick?.cancel();
    _tick = null;
    emit(const VisibilityState());
  }

  @override
  Future<void> close() async {
    _tick?.cancel();
    await super.close();
  }
}
