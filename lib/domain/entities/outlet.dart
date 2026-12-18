class Outlet {
  final String? id;
  final String customerType;
  final String firstName;
  final String lastName;
  final String firmName;
  final String mobileNumber;
  final String email;
  final String address;
  final String state;
  final String district;
  final String city;
  final String pinCode;
  final List<String> photos;
  final String? area;
  final double? latitude;
  final double? longitude;
  final bool alreadyVisited;
  final bool planned;
  final String? planId;
  final bool photoRequired;

  Outlet({
    this.id,
    required this.customerType,
    required this.firstName,
    required this.lastName,
    required this.firmName,
    required this.mobileNumber,
    required this.email,
    required this.address,
    required this.state,
    required this.district,
    required this.city,
    required this.pinCode,
    required this.photos,
    this.area,
    this.latitude,
    this.longitude,
    this.alreadyVisited = false,
    this.planned = false,
    this.planId,
    this.photoRequired = false,
  });

  Outlet copyWith({
    String? id,
    String? customerType,
    String? firstName,
    String? lastName,
    String? firmName,
    String? mobileNumber,
    String? email,
    String? address,
    String? state,
    String? district,
    String? city,
    String? pinCode,
    List<String>? photos,
    String? area,
    double? latitude,
    double? longitude,
    bool? alreadyVisited,
    bool? planned,
    String? planId,
    bool? photoRequired,
  }) {
    return Outlet(
      id: id ?? this.id,
      customerType: customerType ?? this.customerType,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      firmName: firmName ?? this.firmName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      address: address ?? this.address,
      state: state ?? this.state,
      district: district ?? this.district,
      city: city ?? this.city,
      pinCode: pinCode ?? this.pinCode,
      photos: photos ?? this.photos,
      area: area ?? this.area,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      alreadyVisited: alreadyVisited ?? this.alreadyVisited,
      planned: planned ?? this.planned,
      planId: planId ?? this.planId,
      photoRequired: photoRequired ?? this.photoRequired,
    );
  }

  String get customerTypeCode {
    final raw = customerType.trim().toUpperCase();
    if (raw.contains('DISTRIBUTOR') || raw == 'D') return 'DISTRIBUTOR';
    if (raw.contains('MECHANIC') || raw == 'M') return 'MECHANIC';
    return 'RETAILER';
  }

  String get customerTypeLabel {
    switch (customerTypeCode) {
      case 'DISTRIBUTOR':
        return 'Distributor';
      case 'MECHANIC':
        return 'Mechanic';
      case 'RETAILER':
      default:
        return 'Retailer';
    }
  }

  factory Outlet.fromJson(Map<String, dynamic> json) {
    final rawType = json['customerTypeCode']?.toString() ??
        json['customerType']?.toString() ??
        json['type']?.toString() ??
        'RETAILER';

    return Outlet(
      id: (json['id'] ?? json['uuid'])?.toString(),
      customerType: rawType,
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      firmName: json['firmName']?.toString() ?? '',
      mobileNumber: json['mobileNumber']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      district: json['district']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      pinCode: json['pinCode']?.toString() ?? '',
      photos: (json['photos'] as List?)?.map((e) => e.toString()).toList() ?? [],
      area: json['area']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      alreadyVisited: json['alreadyVisited'] == true || json['isAlreadyVisited'] == true,
      planned: json['planned'] == true,
      planId: (json['planId'] ?? json['planUuid'])?.toString(),
      photoRequired: json['photoRequired'] == true ||
          (json['dataAvailability'] is Map && json['dataAvailability']['photoRequired'] == true),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerType': customerType,
      'firstName': firstName,
      'lastName': lastName,
      'firmName': firmName,
      'mobileNumber': mobileNumber,
      'email': email,
      'address': address,
      'state': state,
      'district': district,
      'city': city,
      'pinCode': pinCode,
      'photos': photos,
      'area': area,
      'latitude': latitude,
      'longitude': longitude,
      'alreadyVisited': alreadyVisited,
      'planned': planned,
      'planId': planId,
      'photoRequired': photoRequired,
    };
  }
}
