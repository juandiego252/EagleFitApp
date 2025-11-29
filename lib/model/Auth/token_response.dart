class TokenResponse {
  final String accessToken;
  final String refreshToken;

  TokenResponse({required this.accessToken, required this.refreshToken});

  factory TokenResponse.fromJson(Map<String, dynamic> json) {
    return TokenResponse(
      accessToken: json['accessToken'] ?? json['AccessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? json['RefreshToken'] ?? '',
    );
  }
}
