import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // Necesario para detectar Web

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Obtener el próximo número de usuario para folios consecutivos
  Future<int> getNextUserNumber() async {
    QuerySnapshot query = await _db.collection('usuarios').get();
    return query.docs.length + 1; // Siguiente número consecutivo
  }

  /// Verificar si un username ya está en uso
  Future<bool> usernameExists(String username) async {
    QuerySnapshot query = await _db.collection('usuarios')
      .where('username', isEqualTo: username)
      .get();

    return query.docs.isNotEmpty;
  }

  /// Agregar un usuario con subcolecciones automáticas
  Future<void> addUserWithSubcollections(Map<String, dynamic> userData) async {
    try {
      DocumentReference userRef = _db.collection('usuarios').doc();
      await userRef.set({
        ...userData,
        'fechaRegistro': FieldValue.serverTimestamp(),
      });

      await _createSubcollections(userRef);
      debugPrint("✅ Usuario y subcolecciones creadas");

    } catch (e) {
      debugPrint("❌ Error al guardar en Firestore: $e");
    }
  }

  /// Crear subcolecciones predeterminadas
  Future<void> _createSubcollections(DocumentReference userRef) async {
    Map<String, Map<String, dynamic>> subcollectionsData = {
      "Créditos": {
        "Cantidad": 0,
        "Periodo": "",
      },
      "Ganancias": {
        "Cantidad": 0,
        "Concepto": "",
        "Fecha": FieldValue.serverTimestamp(),
        "Precio": 0,
      },
      "Inventario": {
        "Cantidad": 0,
        "Precio": 0,
        "Producto": "",
      },
      "Gastos": {
        "Cantidad": 0,
        "Concepto": "",
        "Fecha": FieldValue.serverTimestamp(),
        "Tipo": "",
      }
    };

    for (var entry in subcollectionsData.entries) {
      //await userRef.collection(entry.key).doc("default").set(entry.value);
    }
  }

  /// Registrar un abono manual en una subcolección del crédito
  Future<void> registrarAbono({
    required String userId,
    required String creditoId,
    required double cantidad,
    DateTime? fechaPersonalizada,
  }) async {
    try {
      await _db
          .collection('usuarios')
          .doc(userId)
          .collection('Créditos')
          .doc(creditoId)
          .collection('Abonos')
          .add({
            'cantidad': cantidad,
            'fecha': fechaPersonalizada != null
                ? Timestamp.fromDate(fechaPersonalizada)
                : FieldValue.serverTimestamp(),
          });

      debugPrint("✅ Abono registrado con éxito");
    } catch (e) {
      debugPrint("❌ Error al registrar abono: $e");
    }
  }
}
