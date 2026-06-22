class Shoe {
  final int groupId;
  final String shoeIndex; // Changed from int to String (API returns "i", "ii", etc.)
  final String sizeRange;
  final String shoeName;
  final String shoeDetails;
  final String? ulcerBuyUrl;
  final String? ulcerImageUrl;
  final String? nonulcerBuyUrl;
  final String? nonulcerImageUrl;

  Shoe({
    required this.groupId,
    required this.shoeIndex,
    required this.sizeRange,
    required this.shoeName,
    required this.shoeDetails,
    this.ulcerBuyUrl,
    this.ulcerImageUrl,
    this.nonulcerBuyUrl,
    this.nonulcerImageUrl,
  });

  factory Shoe.fromJson(Map<String, dynamic> json) {
    return Shoe(
      groupId: json['group_id'] ?? 0,
      shoeIndex: json['shoe_index']?.toString() ?? '',
      sizeRange: json['size_range'] ?? '',
      shoeName: json['shoe_name'] ?? '',
      shoeDetails: json['shoe_details'] ?? '',
      ulcerBuyUrl: json['ulcer_buy_url'],
      ulcerImageUrl: json['ulcer_image_url'],
      nonulcerBuyUrl: json['nonulcer_buy_url'],
      nonulcerImageUrl: json['nonulcer_image_url'],
    );
  }

  // Helper method to get image URL based on ulcer status
  String getImageUrl(bool hasUlcer) {
    if (hasUlcer && ulcerImageUrl != null && ulcerImageUrl != 'View Image') {
      return ulcerImageUrl!;
    } else if (!hasUlcer && nonulcerImageUrl != null && nonulcerImageUrl != 'View Image') {
      return nonulcerImageUrl!;
    }
    // Fallback to placeholder if URL is just text
    return 'https://via.placeholder.com/300x200?text=${Uri.encodeComponent(shoeName)}';
  }

  // Helper method to get buy URL based on ulcer status
  String? getBuyUrl(bool hasUlcer) {
    if (hasUlcer && ulcerBuyUrl != null && ulcerBuyUrl != 'Buy Now') {
      return ulcerBuyUrl;
    } else if (!hasUlcer && nonulcerBuyUrl != null && nonulcerBuyUrl != 'Buy Now') {
      return nonulcerBuyUrl;
    }
    return null;
  }
  
  // Check if this shoe is recommended for ulcer patients
  bool isUlcerRecommended() {
    return ulcerBuyUrl != null && ulcerBuyUrl != 'Buy Now';
  }
}