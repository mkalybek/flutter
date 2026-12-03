/// Every cast below is a claim about the server. A false claim throws a
/// TypeError that names the field; the repository turns it into
/// BadResponseException.
class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.address,
    required this.company,
    this.website,
  });

  final int id;
  final String name;
  final String username;
  final String email;

  /// Raw, as the server sends it: "1-770-736-8031 x56442".
  final String phone;

  /// The only field we treat as optional.
  final String? website;
  final Address address;
  final ({String name, String catchPhrase}) company;

  /// Digits and + only, for tel: links.
  String get phoneDigits => phone.replaceAll(RegExp(r'[^\d+]'), '');

  factory User.fromJson(Map<String, dynamic> json) {
    final company = json['company'] as Map<String, dynamic>;
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      website: json['website'] as String?,
      address: Address.fromJson(json['address'] as Map<String, dynamic>),
      company: (
        name: company['name'] as String,
        catchPhrase: company['catchPhrase'] as String,
      ),
    );
  }

  /// The same shape the server sent, so User.fromJson(u.toJson()) == u.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'email': email,
    'phone': phone,
    'website': website,
    'address': address.toJson(),
    'company': {'name': company.name, 'catchPhrase': company.catchPhrase},
  };

  // Identity is the id: the same user from two requests is equal.
  @override
  bool operator ==(Object other) => other is User && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'User($id, $name, ${address.city})';
}

class Address {
  const Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
    required this.geo,
  });

  final String street;
  final String suite;
  final String city;
  final String zipcode;
  final Geo geo;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    street: json['street'] as String,
    suite: json['suite'] as String,
    city: json['city'] as String,
    zipcode: json['zipcode'] as String,
    geo: Geo.fromJson(json['geo'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {
    'street': street,
    'suite': suite,
    'city': city,
    'zipcode': zipcode,
    'geo': geo.toJson(),
  };
}

class Geo {
  const Geo({required this.lat, required this.lng});

  final double lat;
  final double lng;

  // The server sends coordinates as strings: "-37.3159".
  factory Geo.fromJson(Map<String, dynamic> json) => Geo(
    lat: double.parse(json['lat'] as String),
    lng: double.parse(json['lng'] as String),
  );

  Map<String, dynamic> toJson() => {'lat': '$lat', 'lng': '$lng'};
}
