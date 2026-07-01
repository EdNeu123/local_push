import 'package:flutter/material.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';

// Mesmo padrão de inicialização do todo_app_com_armazenamento:
// WidgetsFlutterBinding.ensureInitialized() antes de qualquer await no main()
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o serviço de notificações locais
  await NotificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Local Push Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
