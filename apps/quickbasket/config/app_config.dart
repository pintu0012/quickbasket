class AppConfig {
  const new _();

  static const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const mockServerUrl = String.fromEnvironment('MOCK_SERVER_URL');
  static const graphQlUrl = String.fromEnvironment('GRAPHQL_URL');

  static bool get isProd => flavor == 'prod';
}
