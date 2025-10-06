import 'package:flutter/material.dart';
import '../models/nota.dart';
import '../widgets/nota_card.dart';
import '../widgets/empty_state.dart';
import '../utils/filter_utils.dart';
import '../widgets/filter_carousel.dart';
import 'editar_nota.dart';

class FilterScreen extends StatefulWidget {
  final FilterType filterType;
  final List<Nota> notas;

  const FilterScreen({
    super.key,
    required this.filterType,
    required this.notas,
  });

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  String _busqueda = '';

  List<Nota> get _notasFiltradas {
    List<Nota> notasFiltradas = FilterUtils.filtrarNotas(widget.notas, widget.filterType);
    
    if (_busqueda.isNotEmpty) {
      notasFiltradas = notasFiltradas.where((nota) =>
          nota.titulo.toLowerCase().contains(_busqueda.toLowerCase()) ||
          nota.contenido.toLowerCase().contains(_busqueda.toLowerCase())).toList();
    }
    
    return notasFiltradas;
  }

  void _mostrarBuscador() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getFilterColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.search,
                size: 20,
                color: _getFilterColor(),
              ),
            ),
            const SizedBox(width: 12),
            Text('Buscar en ${FilterUtils.getFilterTitle(widget.filterType).toLowerCase()}'),
          ],
        ),
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Escribe para buscar...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: Icon(Icons.search, color: _getFilterColor()),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
          ),
          onChanged: (value) {
            setState(() {
              _busqueda = value;
            });
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Color _getFilterColor() {
    switch (widget.filterType) {
      case FilterType.todas:
        return const Color(0xFF1E3A8A);
      case FilterType.recientes:
        return const Color(0xFF10B981);
      case FilterType.importantes:
        return const Color(0xFFF59E0B);
      case FilterType.trabajo:
        return const Color(0xFF8B5CF6);
      case FilterType.personal:
        return const Color(0xFFEC4899);
      case FilterType.archivadas:
        return const Color(0xFF6B7280);
    }
  }

  IconData _getFilterIcon() {
    switch (widget.filterType) {
      case FilterType.todas:
        return Icons.grid_view;
      case FilterType.recientes:
        return Icons.schedule;
      case FilterType.importantes:
        return Icons.star;
      case FilterType.trabajo:
        return Icons.business;
      case FilterType.personal:
        return Icons.person;
      case FilterType.archivadas:
        return Icons.archive;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _getFilterColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getFilterIcon(),
                size: 20,
                color: _getFilterColor(),
              ),
            ),
            const SizedBox(width: 12),
            Text(FilterUtils.getFilterTitle(widget.filterType)),
          ],
        ),
        backgroundColor: _getFilterColor(),
        foregroundColor: Colors.white,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: _mostrarBuscador,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_busqueda.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _getFilterColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _getFilterColor().withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: _getFilterColor(), size: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Buscando: "$_busqueda"',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: _getFilterColor(),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _busqueda = ''),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _getFilterColor().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.close,
                        color: _getFilterColor(),
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _notasFiltradas.isEmpty
                ? EmptyState(
                    mensaje: FilterUtils.getFilterTitle(widget.filterType),
                    subtitulo: _busqueda.isNotEmpty 
                        ? 'No se encontraron resultados para "$_busqueda"'
                        : 'No hay notas en esta categoría',
                    icono: _getFilterIcon(),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.8,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _notasFiltradas.length,
                    itemBuilder: (context, index) {
                      final nota = _notasFiltradas[index];
                      return NotaCard(
                        nota: nota,
                        onTap: () async {
                          final notaEditada = await Navigator.push<Nota>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditarNotaPage(nota: nota),
                            ),
                          );
                          if (notaEditada != null && mounted) {
                            // Actualizar la nota en la lista
                            setState(() {});
                          }
                        },
                        onDelete: () {
                          // Implementar eliminación si es necesario
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
