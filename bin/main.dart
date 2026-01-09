import 'package:base_bot/globals.dart';
import 'package:base_bot/infra/custom_bot.dart';
import 'package:base_bot/infra/dependency_injector/injector.dart';
import 'package:base_bot/infra/lavalink/lavalink_manager.dart';
import 'package:base_bot/src/services/api_service.dart';
import 'package:base_bot/utils/custom_env.dart';

void main(List<String> args) async {
  // injeção de dependencias
  final di = Injects.initialize();
  final apiService = di.get<ApiService>();
  final email = await CustomEnv.get<String>(key: 'EMAIL');
  final password = await CustomEnv.get<String>(key: 'PASSWORD');

  // Loing no backend
  await apiService.login(email, password);

  // Inicialização do bot
  await CustomBot().initialize();

  // Inicia o Lavalink
  globalLavalinkManager = LavalinkManager();
  await globalLavalinkManager!.initialize();
}
