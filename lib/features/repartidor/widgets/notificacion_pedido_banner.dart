// lib/widgets/notificacion_pedido_banner.dart
import 'package:flutter/material.dart';

class NotificacionPedidoBanner extends StatelessWidget {
  final String pedidoId;
  final Map<String, dynamic> data;
  final VoidCallback onAceptar;
  final VoidCallback onRechazar;

  const NotificacionPedidoBanner({
    super.key,
    required this.pedidoId,
    required this.data,
    required this.onAceptar,
    required this.onRechazar,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "📦 Nuevo pedido disponible",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            if (data['negocio'] != null) Text("Negocio: ${data['negocio']}"),
            if (data['direccion'] != null)
              Text("Dirección: ${data['direccion']}"),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: onAceptar,
                  icon: const Icon(Icons.check),
                  label: const Text("Aceptar"),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: onRechazar,
                  icon: const Icon(Icons.close),
                  label: const Text("Rechazar"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
