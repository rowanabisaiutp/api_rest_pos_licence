import 'package:flutter/material.dart';
import '../models/nota.dart';
import '../widgets/nota_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/filter_carousel.dart';
import '../utils/filter_utils.dart';

class NotasHomePage extends StatefulWidget {
  const NotasHomePage({super.key});

  @override
  State<NotasHomePage> createState() => _NotasHomePageState();
}

class _NotasHomePageState extends State<NotasHomePage> with TickerProviderStateMixin {
  List<Nota> _notas = [];
  String _busqueda = '';
  FilterType _filtroActual = FilterType.todas;
  bool _isMenuOpen = false;
  bool _isFabMenuOpen = false;
  late AnimationController _fabAnimationController;
  late AnimationController _fabMenuAnimationController;
  late Animation<double> _fabScaleAnimation;

  @override
  void initState() {
    super.initState();
    _cargarNotas();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _fabMenuAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fabScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _fabMenuAnimationController.dispose();
    super.dispose();
  }

  void _cargarNotas() {
    setState(() {
      _notas = [
        Nota(
          id: '1',
          titulo: 'Reunión de equipo',
          contenido: 'Preparar presentación para la reunión del lunes. Incluir métricas del Q4.',
          fechaCreacion: DateTime.now().subtract(const Duration(days: 1)),
          fechaModificacion: DateTime.now().subtract(const Duration(hours: 2)),
          categoria: CategoriaNota.trabajo,
          esImportante: true,
        ),
        Nota(
          id: '2',
          titulo: 'Ideas para el proyecto',
          contenido: 'Brainstorming de nuevas funcionalidades para la app móvil.',
          fechaCreacion: DateTime.now().subtract(const Duration(days: 3)),
          fechaModificacion: DateTime.now().subtract(const Duration(days: 1)),
          categoria: CategoriaNota.trabajo,
          esImportante: false,
        ),
        Nota(
          id: '3',
          titulo: 'Lista de compras',
          contenido: 'Leche, pan, huevos, frutas, verduras para la semana.',
          fechaCreacion: DateTime.now().subtract(const Duration(hours: 5)),
          fechaModificacion: DateTime.now().subtract(const Duration(hours: 1)),
          categoria: CategoriaNota.personal,
          esImportante: false,
        ),
        Nota(
          id: '4',
          titulo: 'Cumpleaños de mamá',
          contenido: 'Recordar comprar regalo y reservar restaurante para el 15 de marzo.',
          fechaCreacion: DateTime.now().subtract(const Duration(days: 5)),
          fechaModificacion: DateTime.now().subtract(const Duration(days: 2)),
          categoria: CategoriaNota.personal,
          esImportante: true,
        ),
      ];
    });
  }

  List<Nota> get _notasFiltradas {
    List<Nota> notasFiltradas = FilterUtils.filtrarNotas(_notas, _filtroActual);
    
    if (_busqueda.isNotEmpty) {
      notasFiltradas = notasFiltradas.where((nota) =>
          nota.titulo.toLowerCase().contains(_busqueda.toLowerCase()) ||
          nota.contenido.toLowerCase().contains(_busqueda.toLowerCase())).toList();
    }
    
    return notasFiltradas;
  }

  int get _notasRecientes {
    final ahora = DateTime.now();
    return _notas.where((nota) {
      final diferencia = ahora.difference(nota.fechaModificacion);
      return diferencia.inDays <= 7;
    }).length;
  }

  String get _ultimaNota {
    if (_notas.isEmpty) return '';
    final ultima = _notas.reduce((a, b) => 
        a.fechaModificacion.isAfter(b.fechaModificacion) ? a : b);
    return ultima.titulo.isEmpty ? 'Sin título' : ultima.titulo;
  }


  void _editarNota(Nota nota) async {
    // Determinar el tipo de editor basado en el título de la nota
    String tipoEditor = 'Nota';
    if (nota.titulo.startsWith('Tareas:')) {
      tipoEditor = 'Tareas';
    } else if (nota.titulo.startsWith('Lista:')) {
      tipoEditor = 'Lista';
    } else if (nota.titulo.startsWith('Tabla:')) {
      tipoEditor = 'Tabla';
    }
    
    final notaEditada = await _mostrarEditorEspecifico(tipoEditor, nota);
    
    if (notaEditada != null) {
      setState(() {
        final index = _notas.indexWhere((n) => n.id == nota.id);
        if (index != -1) {
          _notas[index] = notaEditada;
        }
      });
    }
  }


  void _eliminarNota(Nota nota) {
    setState(() {
      _notas.removeWhere((n) => n.id == nota.id);
    });
  }

  void _toggleMenu() {
    setState(() {
      _isMenuOpen = !_isMenuOpen;
    });
  }

  void _toggleFabMenu() {
    setState(() {
      _isFabMenuOpen = !_isFabMenuOpen;
    });
    
    if (_isFabMenuOpen) {
      _fabMenuAnimationController.forward();
    } else {
      _fabMenuAnimationController.reverse();
    }
  }

  void _closeFabMenu() {
    if (_isFabMenuOpen) {
      _toggleFabMenu();
    }
  }

  void _crearNotaTipo(String tipo) async {
    _toggleFabMenu();
    final nota = await _mostrarEditorEspecifico(tipo, null);
    
    if (nota != null) {
      setState(() {
        _notas.insert(0, nota);
      });
    }
  }

  Future<Nota?> _mostrarEditorEspecifico(String tipo, Nota? nota) async {
    return await showModalBottomSheet<Nota>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        switch (tipo) {
          case 'Tareas':
            return _EditorTareasModal(nota: nota);
          case 'Nota':
            return _EditorNotaModal(nota: nota);
                      case 'Tabla':
                        return _EditorNotaModal(nota: nota);
          case 'Lista':
            return _EditorListaModal(nota: nota);
          default:
            return _EditorNotaModal(nota: nota);
        }
      },
    );
  }

  Widget _buildMenuIcon({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: GestureDetector(
        onTap: _closeFabMenu,
        child: Stack(
          children: [
          Column(
            children: [
              // Buscador flotante
              Container(
                margin: const EdgeInsets.fromLTRB(16, 50, 16, 16),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: _toggleMenu,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A8A).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _isMenuOpen ? Icons.close : Icons.menu,
                          size: 20,
                          color: const Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Notas Empresariales',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _mostrarBuscador(),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A8A).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.search,
                          size: 20,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Indicador de búsqueda activa
              if (_busqueda.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A8A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF1E3A8A).withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search,
                        size: 16,
                        color: const Color(0xFF1E3A8A),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Buscando: "$_busqueda"',
                        style: TextStyle(
                          color: const Color(0xFF1E3A8A),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _busqueda = '';
                          });
                        },
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: const Color(0xFF1E3A8A),
                        ),
                      ),
                    ],
                  ),
                ),
              // Dashboard Card
              DashboardCard(
                totalNotas: _notas.length,
                notasRecientes: _notasRecientes,
                ultimaNota: _ultimaNota,
              ),
              // Filtros
              FilterCarousel(
                selectedFilter: _filtroActual,
                onFilterChanged: (filtro) {
                  setState(() {
                    _filtroActual = filtro;
                  });
                },
              ),
              // Indicador de filtro activo
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getFilterColor(_filtroActual).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getFilterColor(_filtroActual).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getFilterIcon(_filtroActual),
                      size: 16,
                      color: _getFilterColor(_filtroActual),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      FilterUtils.getFilterTitle(_filtroActual),
                      style: TextStyle(
                        color: _getFilterColor(_filtroActual),
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '(${FilterUtils.getFilterCount(_notas, _filtroActual)})',
                      style: TextStyle(
                        color: _getFilterColor(_filtroActual).withOpacity(0.7),
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Grid de notas
              Expanded(
                child: _notasFiltradas.isEmpty
                    ? const EmptyState()
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.8,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: _notasFiltradas.length,
                        itemBuilder: (context, index) {
                          final nota = _notasFiltradas[index];
                          return NotaCard(
                            nota: nota,
                            onTap: () => _editarNota(nota),
                            onDelete: () => _eliminarNota(nota),
                          );
                        },
                      ),
              ),
            ],
          ),
          // Menú de iconos desplegable
          if (_isMenuOpen)
            Positioned(
              top: 100,
              left: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildMenuIcon(
                      icon: Icons.settings,
                      label: 'Configuración',
                      color: const Color(0xFF1E3A8A),
                      onTap: () {
                        _toggleMenu();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Configuración seleccionado'),
                            backgroundColor: Color(0xFF1E3A8A),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMenuIcon(
                      icon: Icons.notifications,
                      label: 'Notificaciones',
                      color: const Color(0xFF10B981),
                      onTap: () {
                        _toggleMenu();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Notificaciones seleccionado'),
                            backgroundColor: Color(0xFF10B981),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildMenuIcon(
                      icon: Icons.help,
                      label: 'Ayuda',
                      color: const Color(0xFF6B7280),
                      onTap: () {
                        _toggleMenu();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Ayuda seleccionado'),
                            backgroundColor: Color(0xFF6B7280),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          // FAB Submenu - Botones de lista y tabla
          if (_isFabMenuOpen)
            Positioned(
              bottom: 130,
              right: 40,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Botón de Tareas
                  GestureDetector(
                    onTap: () => _crearNotaTipo('Tareas'),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1E3A8A).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.checklist, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Tareas',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Botón de Nota
                  GestureDetector(
                    onTap: () => _crearNotaTipo('Nota'),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1E3A8A).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.note_add, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Nota',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Botón de Lista
                  GestureDetector(
                    onTap: () => _crearNotaTipo('Lista'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1E3A8A).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.list, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Lista',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        ),
      ),
      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 16, right: 16),
        child: AnimatedBuilder(
          animation: _fabScaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _fabScaleAnimation.value,
              child: GestureDetector(
                onTapDown: (_) => _fabAnimationController.forward(),
                onTapUp: (_) {
                  _fabAnimationController.reverse();
                  _toggleFabMenu();
                },
                onTapCancel: () => _fabAnimationController.reverse(),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: _isFabMenuOpen 
                          ? [const Color(0xFFEF4444), const Color(0xFFDC2626)]
                          : [const Color(0xFF1E3A8A), const Color(0xFF3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_isFabMenuOpen ? const Color(0xFFEF4444) : const Color(0xFF1E3A8A)).withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isFabMenuOpen ? Icons.close : Icons.add_rounded, 
                          size: 22, 
                          color: Colors.white
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isFabMenuOpen ? 'Cerrar' : 'Nueva Nota',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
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
                color: const Color(0xFF1E3A8A).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.search,
                size: 20,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(width: 12),
            const Text('Buscar notas'),
          ],
        ),
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Escribe para buscar en tus notas...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            prefixIcon: const Icon(Icons.search, color: Color(0xFF1E3A8A)),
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

  Color _getFilterColor(FilterType filtro) {
    switch (filtro) {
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

  IconData _getFilterIcon(FilterType filtro) {
    switch (filtro) {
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
}

class _EditorNotaModal extends StatefulWidget {
  final Nota? nota;

  const _EditorNotaModal({this.nota});

  @override
  State<_EditorNotaModal> createState() => _EditorNotaModalState();
}

class _EditorNotaModalState extends State<_EditorNotaModal> {
  late TextEditingController _tituloController;
  late TextEditingController _contenidoController;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.nota?.titulo ?? '');
    _contenidoController = TextEditingController(text: widget.nota?.contenido ?? '');
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _contenidoController.dispose();
    super.dispose();
  }

  void _guardarNota() {
    if (_tituloController.text.trim().isEmpty && _contenidoController.text.trim().isEmpty) {
      _mostrarError('La nota no puede estar vacía');
      return;
    }

    final nota = widget.nota ?? Nota.nueva();
    nota.titulo = _tituloController.text.trim();
    nota.contenido = _contenidoController.text.trim();
    nota.fechaModificacion = DateTime.now();

    Navigator.pop(context, nota);
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Text(mensaje),
          ],
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E3A8A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    widget.nota == null ? Icons.add : Icons.edit,
                    size: 20,
                    color: const Color(0xFF1E3A8A),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.nota == null ? 'Nueva Nota' : 'Editar Nota',
                  style: const TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Title section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.title,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Título de la nota',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _tituloController,
                          decoration: const InputDecoration(
                            hintText: 'Escribe un título descriptivo...',
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Content section
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.description,
                                color: Theme.of(context).colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Contenido',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: TextField(
                              controller: _contenidoController,
                              decoration: const InputDecoration(
                                hintText: 'Escribe el contenido de tu nota aquí...',
                                border: InputBorder.none,
                                alignLabelWithHint: true,
                              ),
                              maxLines: null,
                              expands: true,
                              textAlignVertical: TextAlignVertical.top,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF374151),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Save button at bottom
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _guardarNota,
                icon: const Icon(Icons.save, size: 20),
                label: const Text(
                  'Guardar Nota',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Editor específico para Tareas
class _EditorTareasModal extends StatefulWidget {
  final Nota? nota;

  const _EditorTareasModal({this.nota});

  @override
  State<_EditorTareasModal> createState() => _EditorTareasModalState();
}

class _EditorTareasModalState extends State<_EditorTareasModal> {
  late TextEditingController _tituloController;
  late TextEditingController _tareaController;
  List<String> _tareas = [];

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.nota?.titulo ?? '');
    _tareaController = TextEditingController();
    if (widget.nota?.contenido != null) {
      _tareas = widget.nota!.contenido.split('\n').where((t) => t.isNotEmpty).toList();
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _tareaController.dispose();
    super.dispose();
  }

  void _agregarTarea() {
    if (_tareaController.text.trim().isNotEmpty) {
      setState(() {
        _tareas.add(_tareaController.text.trim());
        _tareaController.clear();
      });
    }
  }

  void _eliminarTarea(int index) {
    setState(() {
      _tareas.removeAt(index);
    });
  }

  void _guardarTareas() {
    if (_tituloController.text.trim().isEmpty && _tareas.isEmpty) {
      _mostrarError('La lista de tareas no puede estar vacía');
      return;
    }

    final nota = widget.nota ?? Nota.nueva();
    nota.titulo = 'Tareas: ${_tituloController.text.trim()}';
    nota.contenido = _tareas.join('\n');
    nota.fechaModificacion = DateTime.now();

    Navigator.pop(context, nota);
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Text(mensaje),
          ],
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.checklist,
                    size: 20,
                    color: Color(0xFFEF4444),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Nueva Lista de Tareas',
                  style: TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Title section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.title,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Título de las tareas',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _tituloController,
                          decoration: const InputDecoration(
                            hintText: 'Escribe un título para tu lista de tareas...',
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Add task section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.add_task,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Agregar tarea',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _tareaController,
                                decoration: const InputDecoration(
                                  hintText: 'Escribe una nueva tarea...',
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (_) => _agregarTarea(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _agregarTarea,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E3A8A),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Tasks list
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.list_alt,
                                color: Theme.of(context).colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Tareas (${_tareas.length})',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: _tareas.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No hay tareas agregadas',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: _tareas.length,
                                    itemBuilder: (context, index) {
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.check_circle_outline,
                                              color: const Color(0xFF1E3A8A),
                                              size: 20,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                _tareas[index],
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  color: Color(0xFF374151),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => _eliminarTarea(index),
                                              child: Icon(
                                                Icons.delete_outline,
                                                color: const Color(0xFFEF4444),
                                                size: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Save button
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _guardarTareas,
                icon: const Icon(Icons.save, size: 20),
                label: const Text(
                  'Guardar Tareas',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Editor específico para Lista
class _EditorListaModal extends StatefulWidget {
  final Nota? nota;

  const _EditorListaModal({this.nota});

  @override
  State<_EditorListaModal> createState() => _EditorListaModalState();
}

class _EditorListaModalState extends State<_EditorListaModal> {
  late TextEditingController _tituloController;
  late TextEditingController _itemController;
  List<String> _items = [];

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.nota?.titulo ?? '');
    _itemController = TextEditingController();
    if (widget.nota?.contenido != null) {
      _items = widget.nota!.contenido.split('\n').where((i) => i.isNotEmpty).toList();
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _itemController.dispose();
    super.dispose();
  }

  void _agregarItem() {
    if (_itemController.text.trim().isNotEmpty) {
      setState(() {
        _items.add(_itemController.text.trim());
        _itemController.clear();
      });
    }
  }

  void _eliminarItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _guardarLista() {
    if (_tituloController.text.trim().isEmpty && _items.isEmpty) {
      _mostrarError('La lista no puede estar vacía');
      return;
    }

    final nota = widget.nota ?? Nota.nueva();
    nota.titulo = 'Lista: ${_tituloController.text.trim()}';
    nota.contenido = _items.join('\n');
    nota.fechaModificacion = DateTime.now();

    Navigator.pop(context, nota);
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 8),
            Text(mensaje),
          ],
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.list,
                    size: 20,
                    color: Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Nueva Lista',
                  style: TextStyle(
                    color: Color(0xFF1F2937),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  // Title section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.title,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Título de la lista',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _tituloController,
                          decoration: const InputDecoration(
                            hintText: 'Escribe un título para tu lista...',
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Add item section
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.add_circle_outline,
                              color: Theme.of(context).colorScheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Agregar elemento',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _itemController,
                                decoration: const InputDecoration(
                                  hintText: 'Escribe un nuevo elemento...',
                                  border: InputBorder.none,
                                ),
                                onSubmitted: (_) => _agregarItem(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _agregarItem,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E3A8A),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Items list
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.format_list_bulleted,
                                color: Theme.of(context).colorScheme.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Elementos (${_items.length})',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: _items.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No hay elementos agregados',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: _items.length,
                                    itemBuilder: (context, index) {
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.circle,
                                              color: const Color(0xFF1E3A8A),
                                              size: 16,
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                _items[index],
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  color: Color(0xFF374151),
                                                ),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () => _eliminarItem(index),
                                              child: Icon(
                                                Icons.delete_outline,
                                                color: const Color(0xFFEF4444),
                                                size: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Save button
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _guardarLista,
                icon: const Icon(Icons.save, size: 20),
                label: const Text(
                  'Guardar Lista',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

