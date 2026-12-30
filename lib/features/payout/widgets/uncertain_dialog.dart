import 'package:flutter/material.dart';

class UncertainDialog extends StatelessWidget {
  const UncertainDialog({super.key});

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Connexion coupée'),
        content: const Text('On ne sait pas si ta demande est partie. Regarde la liste de tes gains : si elle y est, ne la refais pas.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Voir mes gains'))],
      );
}
