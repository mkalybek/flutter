class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.address,
  });

  final int id;
  final String name;
  final String username;
  final String email;
  final Address address;

  // The casts are claims about the server; a wrong type throws TypeError.
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    name: json['name'] as String,
    username: json['username'] as String,
    email: json['email'] as String,
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'email': email,
    'address': address.toJson(),
  };

  String get initials => name
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0])
      .join();
}

class Address {
  const Address({required this.street, required this.city, required this.geo});

  final String street;
  final String city;
  final Geo geo;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    street: json['street'] as String,
    city: json['city'] as String,
    geo: Geo.fromJson(json['geo'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {
    'street': street,
    'city': city,
    'geo': geo.toJson(),
  };
}

class Geo {
  const Geo({required this.lat, required this.lng});

  final double lat;
  final double lng;

  // JSONPlaceholder sends coordinates as strings: "-37.3159".
  factory Geo.fromJson(Map<String, dynamic> json) => Geo(
    lat: double.parse(json['lat'] as String),
    lng: double.parse(json['lng'] as String),
  );

  Map<String, dynamic> toJson() => {'lat': '$lat', 'lng': '$lng'};
}
