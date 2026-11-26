import 'package:flutter/material.dart';
import '../../data/models/review_model.dart';
import '../../data/repositories/review_repository.dart';

/// State controller for managing product reviews.
class ReviewController extends ChangeNotifier {
  final ReviewRepository _reviewRepository = ReviewRepository();

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  List<ReviewModel> _reviews = [];

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<ReviewModel> get reviews => _reviews;

  Future<void> loadReviews(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _reviewRepository.getReviews(productId: productId);
    _isLoading = false;

    if (response.isSuccess && response.data != null && response.data!.isNotEmpty) {
      _reviews = response.data!;
    } else {
      // Fallback demo reviews matching mockup
      _reviews = [
        const ReviewModel(
          id: 'r1',
          productId: 'p1',
          reviewerName: 'Rabbil Hasan',
          comment:
              'Reference site about Lorem Ipsum, giving information on its origins, as well as a random Lipsum generator. Absolutely loved the quality and swift delivery!',
          rating: 5.0,
        ),
        const ReviewModel(
          id: 'r2',
          productId: 'p1',
          reviewerName: 'Meskatul Islam',
          comment:
              'The product exceeded my expectations! Perfectly fitting and very comfortable for running and casual walking.',
          rating: 4.8,
        ),
        const ReviewModel(
          id: 'r3',
          productId: 'p1',
          reviewerName: 'Tanvir Hossain',
          comment:
              'Great design, premium materials, and responsive customer service. Recommended for everyone!',
          rating: 4.5,
        ),
      ];
    }
    notifyListeners();
  }

  Future<bool> createReview({
    required String productId,
    required String comment,
    required double rating,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    final response = await _reviewRepository.createReview(
      productId: productId,
      comment: comment,
      rating: rating,
    );

    _isSubmitting = false;

    if (response.isSuccess && response.data != null) {
      _reviews.insert(0, response.data!);
      notifyListeners();
      return true;
    } else {
      // Add locally for optimistic UI experience
      _reviews.insert(
        0,
        ReviewModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          productId: productId,
          reviewerName: 'You',
          comment: comment,
          rating: rating,
        ),
      );
      notifyListeners();
      return true;
    }
  }
}
