import 'offer_model.dart';

class OfferResponse {
  final List<OfferModel> offers;
  final String? nextCursor;

  OfferResponse({
    required this.offers,
    this.nextCursor,
  });

  factory OfferResponse.fromJson(Map<String, dynamic> json) {
    // The API wraps the actual content in another 'data' object
    final innerData = json['data'] as Map<String, dynamic>? ?? json;
    
    final offersList = innerData['offers'] as List<dynamic>? ?? [];
    
    // Pagination data
    final pagination = innerData['pagination'] as Map<String, dynamic>? ?? innerData;
    
    return OfferResponse(
      offers: offersList.map((e) => OfferModel.fromJson(e as Map<String, dynamic>)).toList(),
      nextCursor: pagination['nextCursor']?.toString(),
    );
  }
}
