import '../repositories/auth_repository.dart';
import '../../data/models/sfa_otp_models.dart';

class SendLoginOtpUseCase {
  final AuthRepository repository;

  SendLoginOtpUseCase(this.repository);

  Future<SendLoginOtpData> execute(String identifier) {
    return repository.sendLoginOtp(identifier);
  }
}
