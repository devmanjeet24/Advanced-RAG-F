class AppConfig {
  // 🔁 Apna FastAPI server URL yahan daalo
  static const String baseUrl = 'http://192.168.1.100:8000';

  static const String modelName   = 'llama-3.3-70b-versatile';
  static const String embedModel  = 'all-MiniLM-L6-v2';
  static const String vectorDB    = 'ChromaDB';
  static const String database    = 'MongoDB';

  static const List<String> ragStrategies = [
    'hybrid_multi',
    'basic',
    'hyde',
    'multi_query',
    'decompose',
    'step_back',
  ];
}