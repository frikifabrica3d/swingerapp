import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/providers/auth_controller.dart';

/// Settings page - Main settings hub.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthUiLoading;

    return AppScaffold(
      title: 'Configuración',
      body: ListView(
        children: [
          const SizedBox(height: 8),
          // Account section
          _buildSectionHeader(theme, 'Cuenta'),
          _buildSettingsTile(
            context,
            icon: Icons.person_outline,
            title: 'Editar perfil',
            subtitle: 'Foto, nombre, bio',
            onTap: () => context.push('/edit-profile'),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.lock_outline,
            title: 'Privacidad',
            subtitle: 'Visibilidad del perfil',
            onTap: () => context.push('/settings/privacy'),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.notifications_outlined,
            title: 'Notificaciones',
            subtitle: 'Push, email, preferencias',
            onTap: () => context.push('/settings/notifications'),
          ),
          const Divider(height: 32),

          // Discovery section
          _buildSectionHeader(theme, 'Descubrimiento'),
          _buildSettingsTile(
            context,
            icon: Icons.tune,
            title: 'Preferencias',
            subtitle: 'Edad, distancia, género',
            onTap: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Próximamente')));
            },
          ),
          _buildSettingsTile(
            context,
            icon: Icons.block,
            title: 'Usuarios bloqueados',
            subtitle: 'Gestionar bloqueos',
            onTap: () => context.push('/settings/blocked'),
          ),
          const Divider(height: 32),

          // App section
          _buildSectionHeader(theme, 'Aplicación'),
          _buildSettingsTile(
            context,
            icon: Icons.help_outline,
            title: 'Ayuda y soporte',
            subtitle: 'FAQ, contacto',
            onTap: () {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Próximamente')));
            },
          ),
          _buildSettingsTile(
            context,
            icon: Icons.info_outline,
            title: 'Acerca de',
            subtitle: 'Versión ${AppConstants.appVersion}',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: AppConstants.appName,
                applicationVersion: AppConstants.appVersion,
                applicationLegalese: '© 2024 SwingerApp',
              );
            },
          ),
          _buildSettingsTile(
            context,
            icon: Icons.description_outlined,
            title: 'Términos y condiciones',
            onTap: () {
              // TODO: Open terms
            },
          ),
          _buildSettingsTile(
            context,
            icon: Icons.privacy_tip_outlined,
            title: 'Política de privacidad',
            onTap: () {
              // TODO: Open privacy policy
            },
          ),
          const Divider(height: 32),

          // Account actions
          _buildSectionHeader(theme, 'Sesión'),
          _buildSettingsTile(
            context,
            icon: Icons.logout,
            title: 'Cerrar sesión',
            titleColor: theme.colorScheme.primary,
            onTap: isLoading
                ? null
                : () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Cerrar sesión'),
                        content: const Text(
                          '¿Estás seguro de que deseas cerrar sesión?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancelar'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Cerrar sesión'),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true && context.mounted) {
                      ref.read(authControllerProvider.notifier).signOut();
                    }
                  },
          ),
          _buildSettingsTile(
            context,
            icon: Icons.delete_forever,
            title: 'Eliminar cuenta',
            titleColor: theme.colorScheme.error,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Eliminar cuenta'),
                  content: const Text(
                    'Esta acción es permanente y no se puede deshacer. '
                    'Se eliminarán todos tus datos, matches y conversaciones.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.error,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Funcionalidad próximamente'),
                          ),
                        );
                      },
                      child: const Text('Eliminar'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Color? titleColor,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(
        icon,
        color: titleColor ?? theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(title, style: TextStyle(color: titleColor)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: onTap != null
          ? Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant)
          : null,
      onTap: onTap,
    );
  }
}
