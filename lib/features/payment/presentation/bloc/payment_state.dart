import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/payment/domain/entities/payment.dart';

/// The pay action and the last payment result.
class PaymentState extends Equatable {
  const PaymentState({this.isBusy = false, this.outcome});

  /// True from the first request until the server answers again.
  final bool isBusy;

  /// New value after every attempt. The order screen listens for it.
  final EAppPaymentOutcome? outcome;

  PaymentState copyWith({
    bool? isBusy,
    EAppPaymentOutcome? outcome,
    bool clearOutcome = false,
  }) {
    return PaymentState(
      isBusy: isBusy ?? this.isBusy,
      outcome: clearOutcome ? null : (outcome ?? this.outcome),
    );
  }

  @override
  List<Object?> get props => [isBusy, outcome];
}
