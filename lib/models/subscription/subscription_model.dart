class SubscriptionModel {
  final String id;
  final String name;
  final String startDate;
  final String endDate;
  final int durationDays;
  final String status;
  final double price;
  final String? description;

  SubscriptionModel({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.durationDays,
    required this.status,
    required this.price,
    this.description,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      startDate: json['start_date']?.toString() ?? '',
      endDate: json['end_date']?.toString() ?? '',
      durationDays: int.tryParse(json['duration_days']?.toString() ?? '0') ?? 0,
      status: json['status']?.toString() ?? 'inactive',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'start_date': startDate,
      'end_date': endDate,
      'duration_days': durationDays,
      'status': status,
      'price': price,
      'description': description,
    };
  }

  SubscriptionModel copyWith({
    String? id,
    String? name,
    String? startDate,
    String? endDate,
    int? durationDays,
    String? status,
    double? price,
    String? description,
  }) {
    return SubscriptionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      durationDays: durationDays ?? this.durationDays,
      status: status ?? this.status,
      price: price ?? this.price,
      description: description ?? this.description,
    );
  }

  bool get isActive => status == 'active';

  bool get isExpired {
    final end = DateTime.tryParse(endDate);
    if (end == null) return true;
    return DateTime.now().isAfter(end);
  }
}
