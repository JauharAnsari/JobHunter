class OfferModel {
  final String offerId;
  final String source;
  final String message;
  final String expiresAt;
  final String status;
  final String createdAt;
  
  // Job details
  final String jobId;
  final String jobTitle;
  final String jobCity;
  final String jobState;
  final int salaryMin;
  final int salaryMax;
  final String currency;
  
  // Sender details
  final String senderName;
  final String senderUsername;
  final String senderAvatar;

  OfferModel({
    required this.offerId,
    required this.source,
    required this.message,
    required this.expiresAt,
    required this.status,
    required this.createdAt,
    required this.jobId,
    required this.jobTitle,
    required this.jobCity,
    required this.jobState,
    required this.salaryMin,
    required this.salaryMax,
    required this.currency,
    required this.senderName,
    required this.senderUsername,
    required this.senderAvatar,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    final job = json['job'] as Map<String, dynamic>? ?? {};
    final location = job['location'] as Map<String, dynamic>? ?? {};
    final salary = job['salary'] as Map<String, dynamic>? ?? {};
    final offeredBy = json['offeredBy'] as Map<String, dynamic>? ?? {};

    return OfferModel(
      offerId: json['_id']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      expiresAt: json['expiresAt']?.toString() ?? DateTime.now().toIso8601String(),
      status: json['status']?.toString() ?? 'pending',
      createdAt: json['createdAt']?.toString() ?? DateTime.now().toIso8601String(),
      jobId: job['jobId']?.toString() ?? '',
      jobTitle: job['title']?.toString() ?? 'Unknown Job',
      jobCity: location['city']?.toString() ?? '',
      jobState: location['state']?.toString() ?? '',
      salaryMin: (salary['min'] as num?)?.toInt() ?? 0,
      salaryMax: (salary['max'] as num?)?.toInt() ?? 0,
      currency: salary['currency']?.toString() ?? 'INR',
      senderName: offeredBy['name']?.toString() ?? 'Unknown Sender',
      senderUsername: offeredBy['username']?.toString() ?? '',
      senderAvatar: offeredBy['avatar']?.toString() ?? '',
    );
  }

  OfferModel copyWith({
    String? status,
  }) {
    return OfferModel(
      offerId: offerId,
      source: source,
      message: message,
      expiresAt: expiresAt,
      status: status ?? this.status,
      createdAt: createdAt,
      jobId: jobId,
      jobTitle: jobTitle,
      jobCity: jobCity,
      jobState: jobState,
      salaryMin: salaryMin,
      salaryMax: salaryMax,
      currency: currency,
      senderName: senderName,
      senderUsername: senderUsername,
      senderAvatar: senderAvatar,
    );
  }

  bool get isExpired {
    try {
      return DateTime.parse(expiresAt).isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  bool get isPending => status == 'pending';
}
