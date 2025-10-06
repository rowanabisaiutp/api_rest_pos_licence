enum CategoriaNota {
  trabajo,
  personal,
  importante,
  archivada,
}

class Nota {
  final String id;
  String titulo;
  String contenido;
  DateTime fechaCreacion;
  DateTime fechaModificacion;
  CategoriaNota categoria;
  bool esImportante;

  Nota({
    required this.id,
    required this.titulo,
    required this.contenido,
    required this.fechaCreacion,
    required this.fechaModificacion,
    this.categoria = CategoriaNota.personal,
    this.esImportante = false,
  });

  Nota.nueva()
      : id = DateTime.now().millisecondsSinceEpoch.toString(),
        titulo = '',
        contenido = '',
        fechaCreacion = DateTime.now(),
        fechaModificacion = DateTime.now(),
        categoria = CategoriaNota.personal,
        esImportante = false;
}
