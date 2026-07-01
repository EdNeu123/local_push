import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Callback global — chamado quando usuário toca na notificação
// (precisa ser top-level ou static, igual ao handler de background do FCM)
void onNotificationTap(NotificationResponse response) {
  debugPrint('🔔 Notificação tocada! payload: ${response.payload}');
  // Em um app real: usar navegação global aqui
  // Ex: navigatorKey.currentState?.pushNamed('/detalhe', arguments: response.payload);
}

class NotificationService {
  // Instância única (Singleton)
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Canal Android — obrigatório a partir do Android 8.0 (API 26)
  // Sem canal definido, a notificação não aparece
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'canal_local_demo',       // id único do canal
    'Notificações do Demo',   // nome exibido nas configurações do celular
    description: 'Canal de notificações locais do workshop Flutter',
    importance: Importance.high,
  );

  // ─── INICIALIZAÇÃO ────────────────────────────────────────────────────────
  // Chame uma única vez no main(), depois do WidgetsFlutterBinding

  static Future<void> init() async {
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: onNotificationTap,
    );

    // Criar o canal no Android (ignorado no iOS)
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.createNotificationChannel(_channel);

    // Pedir permissão — obrigatório no Android 13+ (API 33+)
    await androidPlugin?.requestNotificationsPermission();
  }

  // ─── EXIBIR IMEDIATAMENTE ─────────────────────────────────────────────────

  static Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload, // dados extras para tratar no onNotificationTap
  }) async {
    await _plugin.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          // Ícone padrão do app — troque por um ícone de notificação dedicado em prod
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: payload,
    );
  }

  // ─── CANCELAR ─────────────────────────────────────────────────────────────

  static Future<void> cancel(int id) => _plugin.cancel(id);

  static Future<void> cancelAll() => _plugin.cancelAll();
}
