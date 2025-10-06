import '../models/nota.dart';
import '../widgets/filter_carousel.dart';

class FilterUtils {
  static List<Nota> filtrarNotas(List<Nota> notas, FilterType filterType) {
    switch (filterType) {
      case FilterType.todas:
        return notas;
      
      case FilterType.recientes:
        final ahora = DateTime.now();
        return notas.where((nota) {
          final diferencia = ahora.difference(nota.fechaModificacion);
          return diferencia.inDays <= 7;
        }).toList();
      
      case FilterType.importantes:
        return notas.where((nota) => nota.esImportante).toList();
      
      case FilterType.trabajo:
        return notas.where((nota) => nota.categoria == CategoriaNota.trabajo).toList();
      
      case FilterType.personal:
        return notas.where((nota) => nota.categoria == CategoriaNota.personal).toList();
      
      case FilterType.archivadas:
        return notas.where((nota) => nota.categoria == CategoriaNota.archivada).toList();
    }
  }

  static String getFilterTitle(FilterType filterType) {
    switch (filterType) {
      case FilterType.todas:
        return 'Todas las notas';
      case FilterType.recientes:
        return 'Notas recientes';
      case FilterType.importantes:
        return 'Notas importantes';
      case FilterType.trabajo:
        return 'Notas de trabajo';
      case FilterType.personal:
        return 'Notas personales';
      case FilterType.archivadas:
        return 'Notas archivadas';
    }
  }

  static int getFilterCount(List<Nota> notas, FilterType filterType) {
    return filtrarNotas(notas, filterType).length;
  }
}