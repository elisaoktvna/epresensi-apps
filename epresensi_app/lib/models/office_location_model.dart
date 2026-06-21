class OfficeLocationModel {
  final int? id;
  final double latitude;
  final double longitude;
  final double radius;

  OfficeLocationModel({this.id, required this.latitude, required this.longitude, required this.radius});

  factory OfficeLocationModel.fromMap(Map<String, dynamic> map) {
    return OfficeLocationModel(
      id: map['id'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      radius: map['radius'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'latitude': latitude, 'longitude': longitude, 'radius': radius};
  }
}