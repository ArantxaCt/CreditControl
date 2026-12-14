import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TarjetasScreen extends StatelessWidget {
  const TarjetasScreen({super.key});

  CollectionReference<Map<String, dynamic>> get _tarjetas {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .collection('tarjetas');
  }

  Future<void> _mostrarFormulario(
    BuildContext context, {
    DocumentSnapshot<Map<String, dynamic>>? tarjeta,
  }) async {
    final nombreController = TextEditingController(
      text: tarjeta?.data()?['nombre'] ?? '',
    );

    final bancoController = TextEditingController(
      text: tarjeta?.data()?['banco'] ?? '',
    );

    final ultimosController = TextEditingController(
      text: tarjeta?.data()?['ultimos4'] ?? '',
    );

    final formKey = GlobalKey<FormState>();

    
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(
              tarjeta == null
                  ? 'Agregar tarjeta'
                  : 'Editar tarjeta',
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la tarjeta',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Campo obligatorio'
                              : null,
                    ),
                    TextFormField(
                      controller: bancoController,
                      decoration: const InputDecoration(
                        labelText: 'Banco',
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Campo obligatorio'
                              : null,
                    ),
                    TextFormField(
                      controller: ultimosController,
                      decoration: const InputDecoration(
                        labelText: 'Últimos 4 dígitos',
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      validator: (value) =>
                          RegExp(r'^\d{4}$').hasMatch(value ?? '')
                              ? null
                              : 'Ingresa exactamente 4 números',
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;

                  final datos = {
                    'nombre': nombreController.text.trim(),
                    'banco': bancoController.text.trim(),
                    'ultimos4': ultimosController.text.trim(),
                  };

                  try {
                    if (tarjeta == null) {
                      await _tarjetas.add(datos);
                    } else {
                      await _tarjetas.doc(tarjeta.id).update(datos);
                    }

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext);
                    }
                  } on FirebaseException catch (e) {
                    if (dialogContext.mounted) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        SnackBar(
                          content: Text(
                            'No se pudo guardar: ${e.code}',
                          ),
                        ),
                      );
                    }
                  }
                },
                child: const Text('Guardar'),
              ),
            ],
          );
        },
      );
  }

  Future<void> _eliminarTarjeta(
    BuildContext context,
    String id,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tarjeta'),
        content: const Text(
          '¿Seguro que deseas eliminar esta tarjeta?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await _tarjetas.doc(id).delete();
    } on FirebaseException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar: ${e.code}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis tarjetas'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _tarjetas.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Error al cargar las tarjetas'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final tarjetas = snapshot.data!.docs;

          if (tarjetas.isEmpty) {
            return const Center(
              child: Text('Todavía no tienes tarjetas registradas'),
            );
          }

          return ListView.builder(
            itemCount: tarjetas.length,
            itemBuilder: (context, index) {
              final tarjeta = tarjetas[index];
              final datos = tarjeta.data();

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: const Icon(Icons.credit_card),
                  title: Text(datos['nombre'] ?? ''),
                  subtitle: Text(
                    '${datos['banco'] ?? ''} •••• ${datos['ultimos4'] ?? ''}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (opcion) {
                      if (opcion == 'editar') {
                        _mostrarFormulario(
                          context,
                          tarjeta: tarjeta,
                        );
                      } else if (opcion == 'eliminar') {
                        _eliminarTarjeta(context, tarjeta.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'editar',
                        child: Text('Editar'),
                      ),
                      const PopupMenuItem(
                        value: 'eliminar',
                        child: Text('Eliminar'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}