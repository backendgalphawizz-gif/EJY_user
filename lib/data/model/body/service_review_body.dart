class ServiceReviewBody {
  final String serviceId;
  final String rating;
  final String comment;
  final String? bookingId;

  ServiceReviewBody({
    required this.serviceId,
    required this.rating,
    required this.comment,
    this.bookingId,
  });
}
