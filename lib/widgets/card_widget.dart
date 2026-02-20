import 'package:flutter/material.dart';

/// Card com estado interno:
/// - contém um input
/// - botão salvar
/// - ao salvar, atualiza o texto exibido
///
/// Angular paralelo:
/// - textDisplayed = variável do componente
/// - controller.text = parecido com pegar valor do FormControl
/// - setState() = "gatilho de render" (como change detection após evento)
class CardWidget extends StatefulWidget {
  // "Input" inicial (tipo @Input() no Angular)
  final String initialText;

  const CardWidget({super.key, required this.initialText});

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget> {
  // Controller do input (equivalente a ter um FormControl)
  final TextEditingController _controller = TextEditingController();

  // Estado local que vai aparecer na tela
  late String _textDisplayed;

  @override
  void initState() {
    super.initState();

    // Inicializa o texto exibido com o que veio do "Input"
    _textDisplayed = widget.initialText;

    // Deixa o input preenchido com o mesmo valor inicial (opcional)
    _controller.text = widget.initialText;
  }

  @override
  void dispose() {
    // IMPORTANTE: liberar recursos do controller (boa prática)
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    // setState = "atualiza estado e re-renderiza"
    setState(() {
      // se o input estiver vazio, volta pro placeholder
      _textDisplayed = _controller.text.trim().isEmpty
          ? "Escreva algo"
          : _controller.text.trim();
    });

    // opcional: fechar teclado depois de salvar
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.deepOrange[300],
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black54,
            blurRadius: 20,
            offset: Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, // ocupa largura toda
        children: [
          // Texto exibido (depende do estado)
          Text(
            _textDisplayed,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          // Input
          TextField(
            controller: _controller, // conecta o input ao controller
            style: const TextStyle(
              color: Colors.white,
            ), // cor do texto digitado
            decoration: InputDecoration(
              hintText: "Digite aqui...",
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
              filled: true,
              fillColor: Colors.black.withOpacity(0.15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Botão salvar
          ElevatedButton(
            onPressed: _save, // callback (tipo (click)="save()")
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orangeAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text("Salvar"),
          ),
        ],
      ),
    );
  }
}
