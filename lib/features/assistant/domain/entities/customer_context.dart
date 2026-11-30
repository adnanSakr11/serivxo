import 'package:equatable/equatable.dart';

class CustomerContext extends Equatable {
  final String? governorate;
  final double? lat;
  final double? lng;
  const CustomerContext({this.governorate, this.lat, this.lng});

  @override
  List<Object?> get props => [governorate, lat, lng];
}
