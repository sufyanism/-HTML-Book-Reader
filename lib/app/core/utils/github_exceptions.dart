class RateLimitException implements Exception {
  final int resetTime;
  RateLimitException(this.resetTime);

  @override
  String toString() =>
      "GitHub rate limit exceeded. Try again later.";
}
