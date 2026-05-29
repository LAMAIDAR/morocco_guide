import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminAccessDeniedWidget extends StatelessWidget {
  final String title;
  final String message;

  const AdminAccessDeniedWidget({
    super.key,
    this.title = 'Acces reserve',
    this.message = 'Cette page est reservee aux administrateurs. Veuillez vous reconnecter avec un compte admin.',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.orange),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go('/profile'),
              icon: const Icon(Icons.logout),
              label: const Text('Reconnexion Admin'),
            ),
          ],
        ),
      ),
    );
  }
}
