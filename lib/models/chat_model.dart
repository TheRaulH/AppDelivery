import 'package:cloud_firestore/cloud_firestore.dart';
class ChatMessageModel {
  final String id;
  final String chatId;
  final String emisorId;
  final String texto;
  final DateTime enviado;

  ChatMessageModel({
    required this.id,
    required this.chatId,
    required this.emisorId,
    required this.texto,
    required this.enviado,
  });

  factory ChatMessageModel.fromMap(Map<String, dynamic> map, String id) =>
      ChatMessageModel(
        id: id,
        chatId: map['chatId'],
        emisorId: map['emisorId'],
        texto: map['texto'],
        enviado: (map['enviado'] as Timestamp).toDate(),
      );

  Map<String, dynamic> toMap() => {
    'chatId': chatId,
    'emisorId': emisorId,
    'texto': texto,
    'enviado': enviado,
  };
}
