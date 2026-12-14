import 'package:equatable/equatable.dart';

/// Whether the rider receives orders, and whether that is being changed.
/// [known] is false until the first answer.
final class RiderOnlineState extends Equatable {
  const RiderOnlineState({
    this.online = false,
    this.known = false,
    this.busy = false,
  });

  final bool online;
  final bool known;
  final bool busy;

  RiderOnlineState copyWith({bool? online, bool? known, bool? busy}) =>
      RiderOnlineState(
        online: online ?? this.online,
        known: known ?? this.known,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [online, known, busy];
}
