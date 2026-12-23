import 'package:equatable/equatable.dart';

/// An amount of dirhams kept as integer fils (1 AED = 100 fils), never a
/// double, so sums and comparisons are exact.
class Money extends Equatable implements Comparable<Money> {
  final int fils;

  const Money.fils(this.fils);

  /// Builds from a dirham value such as `1250` or `1197.5`.
  factory Money.aed(num aed) => Money.fils((aed * 100).round());

  static const Money zero = Money.fils(0);

  /// Dirham value for display or JSON only — never compute with it.
  num get aed => fils % 100 == 0 ? fils ~/ 100 : fils / 100;

  bool get isZero => fils == 0;

  bool get isPositive => fils > 0;

  Money operator +(Money other) => Money.fils(fils + other.fils);

  Money operator -(Money other) => Money.fils(fils - other.fils);

  bool operator <(Money other) => fils < other.fils;

  bool operator <=(Money other) => fils <= other.fils;

  bool operator >(Money other) => fils > other.fils;

  bool operator >=(Money other) => fils >= other.fils;

  /// This amount, or zero when it is negative.
  Money get orZero => fils < 0 ? zero : this;

  static Money min(Money a, Money b) => a <= b ? a : b;

  static Money sum(Iterable<Money> values) => values.fold(zero, (total, m) => total + m);

  /// Share of [of] that this amount covers, between 0 and 1.
  double ratioOf(Money of) => of.fils <= 0 ? 0 : (fils / of.fils).clamp(0, 1).toDouble();

  @override
  int compareTo(Money other) => fils.compareTo(other.fils);

  @override
  List<Object?> get props => [fils];

  @override
  String toString() => 'AED $aed';
}
