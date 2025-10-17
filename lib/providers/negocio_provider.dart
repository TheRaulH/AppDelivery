import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import 'package:appdelivery/models/negocio_model.dart';
import 'package:appdelivery/models/producto_model.dart';
import 'package:appdelivery/services/negocio_service.dart';

/// Estado del negocio
class NegocioState {
  final bool isLoading;
  final List<NegocioModel> negocios;
  final NegocioModel? negocioSeleccionado;
  final List<ProductoModel> productosDelNegocio;
  final String? error;
  final String categoriaFiltro;

  /// 📌 Campos para formularios
  final bool isEditing;
  final GlobalKey<FormState> formKey;

  final TextEditingController nombreController;
  final TextEditingController descripcionController;
  final TextEditingController direccionController;
  final TextEditingController telefonoController;

  /// Ubicación (se selecciona en el mapa)
  final LatLng? ubicacion;

  /// Horarios (ej: {"Lunes": {"activo": true, "abre": "09:00", "cierra": "18:00"}})
  final Map<String, Map<String, dynamic>> horarios;

  NegocioState({
    this.isLoading = false,
    this.negocios = const [],
    this.negocioSeleccionado,
    this.productosDelNegocio = const [],
    this.error,
    this.categoriaFiltro = 'Todos',
    this.isEditing = false,
    GlobalKey<FormState>? formKey,
    TextEditingController? nombreController,
    TextEditingController? descripcionController,
    TextEditingController? direccionController,
    TextEditingController? telefonoController,
    this.ubicacion,
    Map<String, Map<String, dynamic>>? horarios,
  }) : formKey = formKey ?? GlobalKey<FormState>(),
       nombreController = nombreController ?? TextEditingController(),
       descripcionController = descripcionController ?? TextEditingController(),
       direccionController = direccionController ?? TextEditingController(),
       telefonoController = telefonoController ?? TextEditingController(),
       horarios =
           horarios ??
           {
             "Lunes": {"activo": true, "abre": "09:00", "cierra": "18:00"},
             "Martes": {"activo": true, "abre": "09:00", "cierra": "18:00"},
             "Miércoles": {"activo": true, "abre": "09:00", "cierra": "18:00"},
             "Jueves": {"activo": true, "abre": "09:00", "cierra": "18:00"},
             "Viernes": {"activo": true, "abre": "09:00", "cierra": "18:00"},
             "Sábado": {"activo": false, "abre": "09:00", "cierra": "18:00"},
             "Domingo": {"activo": false, "abre": "09:00", "cierra": "18:00"},
           };

  NegocioState copyWith({
    bool? isLoading,
    List<NegocioModel>? negocios,
    NegocioModel? negocioSeleccionado,
    List<ProductoModel>? productosDelNegocio,
    String? error,
    String? categoriaFiltro,
    bool? isEditing,
    LatLng? ubicacion,
    Map<String, Map<String, dynamic>>? horarios,
  }) {
    return NegocioState(
      isLoading: isLoading ?? this.isLoading,
      negocios: negocios ?? this.negocios,
      negocioSeleccionado: negocioSeleccionado ?? this.negocioSeleccionado,
      productosDelNegocio: productosDelNegocio ?? this.productosDelNegocio,
      error: error ?? this.error,
      categoriaFiltro: categoriaFiltro ?? this.categoriaFiltro,
      isEditing: isEditing ?? this.isEditing,
      formKey: formKey,
      nombreController: nombreController,
      descripcionController: descripcionController,
      direccionController: direccionController,
      telefonoController: telefonoController,
      ubicacion: ubicacion ?? this.ubicacion,
      horarios: horarios ?? this.horarios,
    );
  }
}

/// Notifier para manejar negocios
class NegocioNotifier extends StateNotifier<NegocioState> {
  final NegocioService _negocioService;

  NegocioNotifier(this._negocioService) : super(NegocioState());

  /// Alternar entre vista/edición
  void toggleEditing() {
    state = state.copyWith(isEditing: !state.isEditing);
  }

  /// 📌 Inicializar controllers con datos del negocio
  void cargarEnFormulario(NegocioModel negocio) {
    state.nombreController.text = negocio.nombreNegocio;
    state.descripcionController.text = negocio.descripcion;
    state.direccionController.text = negocio.direccion;
    state.telefonoController.text = negocio.telefono ?? "";
    state = state.copyWith(
      negocioSeleccionado: negocio,
      ubicacion: LatLng(
        negocio.ubicacion.latitude,
        negocio.ubicacion.longitude,
      ),
      horarios:
          negocio.horarios != null
              ? negocio.horarios!.map(
                (k, v) => MapEntry(k, {
                  "activo": true,
                  "abre": v.split("-")[0],
                  "cierra": v.split("-")[1],
                }),
              )
              : state.horarios,
    );
  }

  /// 📌 Guardar cambios (crear o actualizar)
  Future<void> guardarNegocio({String? ownerUid}) async {
    if (!state.formKey.currentState!.validate()) return;

    try {
      state = state.copyWith(isLoading: true, error: null);

      final negocio = NegocioModel(
        id: state.negocioSeleccionado?.id ?? "",
        ownerUid: ownerUid ?? state.negocioSeleccionado!.ownerUid,
        nombreNegocio: state.nombreController.text,
        descripcion: state.descripcionController.text,
        categoria: state.negocioSeleccionado?.categoria ?? "General",
        ubicacion: GeoPoint(
          state.ubicacion?.latitude ?? 0,
          state.ubicacion?.longitude ?? 0,
        ),
        direccion: state.direccionController.text,
        telefono:
            state.telefonoController.text.isNotEmpty
                ? state.telefonoController.text
                : null,
        fotoUrl: state.negocioSeleccionado?.fotoUrl,
        horarios: state.horarios.map(
          (k, v) => MapEntry(k, "${v["abre"]}-${v["cierra"]}"),
        ),
      );

      if (state.negocioSeleccionado == null) {
        await _negocioService.crearNegocio(negocio);
      } else {
        await _negocioService.actualizarNegocio(negocio);
      }

      state = state.copyWith(
        isLoading: false,
        negocioSeleccionado: negocio,
        isEditing: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Error al guardar negocio: $e",
      );
    }
  }

  /// 📌 Actualizar ubicación desde el mapa
  void setUbicacion(LatLng ubicacion) {
    state = state.copyWith(ubicacion: ubicacion);
  }

  /// 📌 Cambiar horario de un día
  void toggleDia(String dia, bool activo) {
    final updated = Map<String, Map<String, dynamic>>.from(state.horarios);
    updated[dia]!["activo"] = activo;
    state = state.copyWith(horarios: updated);
  }

   

  // 📌 Cambiar categoría de filtro
  void cambiarCategoriaFiltro(String categoria) {
    state = state.copyWith(categoriaFiltro: categoria);
  }

  // 📌 Obtener negocio por ID
  Future<void> obtenerNegocioPorId(String id) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final negocio = await _negocioService.getNegocioById(id);

      if (negocio != null) {
        cargarEnFormulario(negocio);
      }

      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Error al obtener negocio: $e",
      );
    }
  }

  Future<void> obtenerNegocioPorOwnerID(String ownerID) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final negocio = await _negocioService.getNegocioPorOwnerUid(ownerID);
      if (negocio != null) {
        cargarEnFormulario(negocio);
      }
      

      //cargar los productos del negocio en la lista de productos
      final productosStream = _negocioService.getProductosDeNegocio(negocio!.id);
      productosStream.listen((productos) {
        state = state.copyWith(productosDelNegocio: productos);
      });

      
      state = state.copyWith(isLoading: false);

    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: "Error al obtener negocio: $e",
      );
    }
  }

}

/// Providers
final negocioServiceProvider = Provider<NegocioService>((ref) {
  return NegocioService();
});

final negocioNotifierProvider =
    StateNotifierProvider<NegocioNotifier, NegocioState>((ref) {
      final negocioService = ref.watch(negocioServiceProvider);
      return NegocioNotifier(negocioService);
    });

/// Streams (se mantienen igual)
final todosNegociosProvider = StreamProvider<List<NegocioModel>>((ref) {
  final negocioService = ref.watch(negocioServiceProvider);
  return negocioService.getNegocios();
});

final productosDeNegocioProvider =
    StreamProvider.family<List<ProductoModel>, String>((ref, negocioId) {
      final negocioService = ref.watch(negocioServiceProvider);
      return negocioService.getProductosDeNegocio(negocioId);
    });
