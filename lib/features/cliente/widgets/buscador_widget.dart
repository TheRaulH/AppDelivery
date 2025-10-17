import 'package:flutter/material.dart';

class BuscadorWidget extends StatelessWidget {
  final bool enabled;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Function()? onTap;
  final Function()? onClear;

  const BuscadorWidget({
    super.key,
    this.enabled = false,
    this.controller,
    this.focusNode,
    this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          TextField(
            enabled: enabled,
            controller: controller,
            focusNode: focusNode,
            onTap: onTap,
            readOnly: !enabled,
            decoration: InputDecoration(
              hintText: "Buscar comida, restaurantes...",
              hintStyle: TextStyle(color: Colors.grey[400]),
              prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.only(
                left: 48,
                right: 48,
                top: 16,
                bottom: 16,
              ),
            ),
          ),
          Positioned(
            right: 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (controller != null && controller!.text.isNotEmpty)
                  AnimatedOpacity(
                    opacity: 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: InkWell(
                      onTap: onClear,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Icon(Icons.clear, color: Colors.grey[400]),
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
                if (enabled)
                  AnimatedOpacity(
                    opacity: 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.tune, color: Colors.grey[400]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
