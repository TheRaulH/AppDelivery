// lib/core/constants.dart

class AppConstants {
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String pedidosCollection = 'pedidos';
  static const String ofertasCollection = 'ofertas';
  static const String chatsCollection = 'chats';
  static const String productosCollection = 'productos';

  // Storage Paths
  static const String userProfilePicturesPath = 'profile_pictures';
  static const String productImagesPath = 'product_images';

  // Roles de usuario
   static const String clienteRole = 'cliente';
  static const String vendedorRole = 'vendedor';
  static const String repartidorRole = 'repartidor';
  static const String adminRole = 'admin';
  

  // Estados de pedido
  static const String pedidoPendiente = 'pendiente';
  static const String pedidoAceptado = 'aceptado';
  static const String pedidoEnCamino = 'en_camino';
  static const String pedidoEntregado = 'entregado';
  static const String pedidoCancelado = 'cancelado';

  // Tiempos y límites
  static const int maxOfertasPorPedido = 3;
  static const Duration tiempoMaximoOferta = Duration(hours: 24);
  static const Duration tiempoActualizacionUbicacion = Duration(seconds: 30);

  // Configuración de Mapas
  static const double defaultMapZoom = 14.0;
  static const double markerAnchor = 0.5;
  static const double driverMarkerSize = 50.0;
  static const double destinationMarkerSize = 40.0;

  // Otros
  static const String appName = 'MiAppDelivery';
  static const String supportEmail = 'soporte@miappdelivery.com';
}

class AssetConstants {
  static const String logoPath = 'assets/images/logo.png';
  static const String emptyStatePath = 'assets/images/empty_state.png';
  static const String errorStatePath = 'assets/images/error_state.png';
  static const String placeholderImage = 'assets/images/placeholder.jpg';

  // Iconos
  static const String iconUser = 'assets/icons/user.png';
  static const String iconDelivery = 'assets/icons/delivery.png';
  static const String iconStore = 'assets/icons/store.png';
  static const String iconAdmin = 'assets/icons/admin.png';
}

const List<String> kCategoriasNegocio = [
  'Restaurante',
  'Pizzería',
  'Hamburguesería',
  'Sushi',
  'Mexicana',
  'China',
  'Italiana',
  'Comida Rápida',
  'Cafetería',
  'Panadería',
  'Pastelería',
  'Mariscos',
  'Carnes',
  'Vegetariano',
  'Postres',
  'Bebidas',
  'Supermercado',
  'Farmacia',
  'Tienda de Conveniencia',
  'Floristería',
  'Librería',
  'Otros',
];

const List<String> kProductTypes = [
  'Comida',
  'Bebidas',
  'Postres',
  'Ensaladas',
  'Sopas',
  'Aperitivos',
  'Especialidades',
  'Otros',
];
