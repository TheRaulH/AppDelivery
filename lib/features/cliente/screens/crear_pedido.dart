import 'package:flutter/material.dart';

void main() => runApp(const CrearPedido());

class CrearPedido extends StatelessWidget {
  const CrearPedido({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material App',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Material App Bar'),
        ),
        body: const Center(
          child: Text('Crear Pedido'),
        ),
      ),
    );
  }
}