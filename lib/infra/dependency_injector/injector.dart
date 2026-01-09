import 'package:base_bot/infra/dependency_injector/dependency_injector.dart';
import 'package:base_bot/src/services/api_service.dart';

class Injects {
  static bool _initialized = false;
  static final DependencyInjector _di = DependencyInjector();

  static DependencyInjector initialize() {
    if (_initialized) return _di;

    // ═══════════════════════════════════════════════════════════
    // 📌 REGISTRE SUAS DEPENDÊNCIAS AQUI
    // ═══════════════════════════════════════════════════════════
    _di.register<ApiService>(() => ApiService());

    _initialized = true;
    return _di;
  }
}
