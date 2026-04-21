class RagResult {
  final String answer;
  final String strategy;
  final List<String> sources;
  final int? totalRetrieved;
  final String? error;

  RagResult({
    required this.answer,
    required this.strategy,
    required this.sources,
    this.totalRetrieved,
    this.error,
  });

  factory RagResult.fromJson(Map<String, dynamic> json) => RagResult(
    answer:         json['answer'] ?? '',
    strategy:       json['strategy'] ?? '',
    sources:        List<String>.from(json['sources'] ?? []),
    totalRetrieved: json['total_retrieved'],
    error:          json['error'],
  );
}