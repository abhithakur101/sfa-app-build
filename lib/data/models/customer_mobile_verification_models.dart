class SendMobileOtpRequest {
  final String mobile;

  SendMobileOtpRequest({required this.mobile});

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
    };
  }
}

class SendMobileOtpResponse {
  final int expiresInSeconds;
  final int resendAfterSeconds;

  SendMobileOtpResponse({
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });

  factory SendMobileOtpResponse.fromJson(Map<String, dynamic> json) {
    final map = (json['data'] is Map<String, dynamic>) ? json['data'] : json;
    return SendMobileOtpResponse(
      expiresInSeconds: (map['expiresInSeconds'] as num?)?.toInt() ?? 300,
      resendAfterSeconds: (map['resendAfterSeconds'] as num?)?.toInt() ?? 60,
    );
  }
}

class VerifyMobileOtpRequest {
  final String mobile;
  final String otp;

  VerifyMobileOtpRequest({
    required this.mobile,
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {
      'mobile': mobile,
      'otp': otp,
    };
  }
}

class VerifyMobileOtpResponse {
  final String verificationToken;
  final DateTime? expiresAt;

  VerifyMobileOtpResponse({
    required this.verificationToken,
    this.expiresAt,
  });

  factory VerifyMobileOtpResponse.fromJson(Map<String, dynamic> json) {
    final map = (json['data'] is Map<String, dynamic>) ? json['data'] : json;

    DateTime? parsedExpiresAt;
    if (map['expiresAt'] != null) {
      try {
        parsedExpiresAt = DateTime.parse(map['expiresAt'].toString());
      } catch (_) {}
    }

    return VerifyMobileOtpResponse(
      verificationToken: map['verificationToken']?.toString() ?? '',
      expiresAt: parsedExpiresAt,
    );
  }
}
