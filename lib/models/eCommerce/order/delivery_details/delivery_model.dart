class Delivery {
  final String weight;
  final String origin;
  final String destination;
  final String service;
  final String locality;

  Delivery({
    required this.weight,
    required this.origin,
    required this.destination,
    required this.service,
    required this.locality,
  });

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      weight: json['weight'] ?? '',
      origin: json['origin'] ?? '',
      destination: json['destination'] ?? '',
      service: json['service'] ?? '',
      locality: json['locality'] ?? 'International', 
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'weight': weight,
      'origin': origin,
      'destination': destination,
      'service': service,
      'locality': locality,
    };
  }
}
