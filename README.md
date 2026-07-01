# 🔔 Local Push Demo

Demo de **notificações locais** em Flutter — sem Firebase, sem servidor, sem complicação.

Desenvolvido para o **Workshop Tema 11 — Push Notifications**  
Desenvolvimento Mobile · Senac Joinville 2026/1

---

## O que é notificação local?

| Local Notification | Remote Push (FCM) |
|---|---|
| Disparada pelo **próprio app** | Disparada por um **servidor externo** |
| Sem Firebase | Requer Firebase + backend |
| Funciona **offline** | Requer internet |
| Alarmes, lembretes, timers | Mensagens, pedidos, promoções |

Este projeto demonstra o tipo **local** — ideal para entender a base antes de partir para o FCM.

---

## Funcionalidades

- **Notificar agora** — exibe uma notificação imediatamente na barra de status
- **Notificar em 5 segundos** — aguarda com loading e dispara após o delay (minimize o app para ver!)
- **Cancelar todas** — limpa notificações pendentes

---

## Estrutura

```
lib/
  main.dart                           # Inicialização do app
  services/
    notification_service.dart         # Toda a lógica de notificação
  screens/
    home_screen.dart                  # UI com os 3 botões
android/app/src/main/
  AndroidManifest.xml                 # Permissão POST_NOTIFICATIONS
```

---

## Como rodar

```bash
flutter pub get
flutter run
```

> Funciona no emulador Android normalmente. Não precisa de celular físico.

---

## Dependência

```yaml
dependencies:
  flutter_local_notifications: ^17.2.0
```

> Se der erro de build no Android, verifique se o `android/app/build.gradle.kts` tem:
> ```kotlin
> compileOptions {
>     isCoreLibraryDesugaringEnabled = true
> }
> dependencies {
>     coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
> }
> ```

---

## Conceitos demonstrados

### 1. Canal Android (obrigatório no Android 8+)
Sem canal criado, a notificação não aparece.

```dart
static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
  'canal_local_demo',
  'Notificações do Demo',
  importance: Importance.high,
);
```

### 2. Inicialização assíncrona no `main()`
Mesmo padrão do `todo_app_com_armazenamento` visto em aula.

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // sempre antes de qualquer await
  await NotificationService.init();
  runApp(const MyApp());
}
```

### 3. Verificar `mounted` após `await`
Boa prática: o widget pode ter sido desmontado enquanto o `Future.delayed` esperava.

```dart
await Future.delayed(const Duration(seconds: 5));
if (!mounted) return; // nunca chamar setState em widget desmontado
```

### 4. Callback de toque (top-level)
Mesma regra do handler de background do FCM: não pode estar dentro de uma classe.

```dart
void onNotificationTap(NotificationResponse response) {
  // response.payload contém os dados passados no show()
  // use para navegar para a tela certa
}
```

---

## Referências

- [flutter_local_notifications — pub.dev](https://pub.dev/packages/flutter_local_notifications)
- [Documentação Flutter](https://docs.flutter.dev)