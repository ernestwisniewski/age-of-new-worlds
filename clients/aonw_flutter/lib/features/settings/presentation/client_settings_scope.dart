import 'package:flutter/widgets.dart';

import '../application/client_settings.dart';
import 'client_settings_controller.dart';

final class ClientSettingsScope
    extends InheritedNotifier<ClientSettingsController> {
  const ClientSettingsScope({
    required ClientSettingsController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static ClientSettingsController? maybeControllerOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<ClientSettingsScope>()
          ?.notifier;

  static bool isLoadedOf(BuildContext context) =>
      maybeControllerOf(context)?.isLoaded ?? true;

  static ClientSettings currentSettingsOf(BuildContext context) =>
      context
          .getInheritedWidgetOfExactType<ClientSettingsScope>()
          ?.notifier
          ?.settings ??
      ClientSettings.defaults;

  static ClientSettings settingsOf(BuildContext context) =>
      maybeControllerOf(context)?.settings ?? ClientSettings.defaults;
}
