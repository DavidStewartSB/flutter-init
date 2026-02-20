import 'package:flutter/material.dart';
import '../widgets/card_widget.dart';

/// Page = tela completa (equivalente a um "page component" no Angular)
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Scaffold = "shell/layout" da tela (header/body/etc)
      backgroundColor: Colors.grey[300],

      appBar: AppBar(
        title: const Text("Primeiro App Flutter"),
        backgroundColor: Colors.orangeAccent,
      ),

      body: Center(
        // Center = centraliza o filho (tipo display:flex + justify/align center)
        child: Column(
          // Column = layout vertical (tipo flex-direction: column)
          mainAxisSize: MainAxisSize.min, // não estica a coluna inteira
          children: const [CardWidget(initialText: "Escreva algo")],
        ),
      ),
    );
  }
}
