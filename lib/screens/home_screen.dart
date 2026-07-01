import 'dart:async';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _notifId = 0;         // ID incremental para cada notificação
  String _status = 'Pronto! Minimize o app e toque nos botões abaixo.';
  bool _aguardando = false;  // controla o estado do botão de 5s

  // ─── AÇÕES ──────────────────────────────────────────────────────────────

  Future<void> _notificarAgora() async {
    _notifId++;
    await NotificationService.show(
      id: _notifId,
      title: '🔔 Notificação Local',
      body: 'Disparada pelo próprio app, sem servidor! (id: $_notifId)',
      payload: 'imediata:$_notifId',
    );
    setState(() => _status = 'Notificação #$_notifId enviada! Veja na barra de status.');
  }

  Future<void> _notificarEm5s() async {
    setState(() {
      _aguardando = true;
      _status = 'Aguardando 5 segundos... minimize o app!';
    });

    await Future.delayed(const Duration(seconds: 5));

    // Checar mounted antes de qualquer setState ou await após um delay
    if (!mounted) return;

    _notifId++;
    await NotificationService.show(
      id: _notifId,
      title: '⏰ Notificação com Delay',
      body: 'Você pediu esta notificação há 5 segundos! (id: $_notifId)',
      payload: 'delay:$_notifId',
    );

    if (!mounted) return;
    setState(() {
      _aguardando = false;
      _status = 'Notificação #$_notifId enviada após 5 segundos!';
    });
  }

  Future<void> _cancelarTodas() async {
    await NotificationService.cancelAll();
    setState(() => _status = 'Todas as notificações pendentes foram canceladas.');
  }

  // ─── UI ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Push Demo'),
        backgroundColor: cs.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card de status
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _status,
                style: TextStyle(fontSize: 14, color: cs.onPrimaryContainer),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 40),

            // Botão 1 — imediata
            FilledButton.icon(
              onPressed: _notificarAgora,
              icon: const Icon(Icons.notifications_active),
              label: const Text('Notificar agora!'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            const SizedBox(height: 14),

            // Botão 2 — delay 5s
            FilledButton.icon(
              onPressed: _aguardando ? null : _notificarEm5s,
              icon: _aguardando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.timer),
              label: Text(_aguardando ? 'Aguardando...' : 'Notificar em 5 segundos'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF059669),
              ),
            ),

            const SizedBox(height: 14),

            // Botão 3 — cancelar
            OutlinedButton.icon(
              onPressed: _cancelarTodas,
              icon: const Icon(Icons.notifications_off_outlined),
              label: const Text('Cancelar todas'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            const Spacer(),

            // Dica
            Text(
              '💡 Dica: minimize o app antes de tocar nos botões\n'
              'para ver a notificação aparecer no sistema!',
              style: TextStyle(fontSize: 13, color: cs.outline),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
