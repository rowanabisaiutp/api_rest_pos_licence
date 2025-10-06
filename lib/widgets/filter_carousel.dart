import 'package:flutter/material.dart';

enum FilterType {
  todas,
  recientes,
  importantes,
  trabajo,
  personal,
  archivadas,
}

class FilterCarousel extends StatefulWidget {
  final FilterType selectedFilter;
  final Function(FilterType) onFilterChanged;

  const FilterCarousel({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  State<FilterCarousel> createState() => _FilterCarouselState();
}

class _FilterCarouselState extends State<FilterCarousel>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<FilterOption> _filters = [
    FilterOption(
      type: FilterType.todas,
      title: 'Todas',
      icon: Icons.grid_view,
      color: const Color(0xFF1E3A8A),
      gradient: const LinearGradient(
        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
      ),
    ),
    FilterOption(
      type: FilterType.recientes,
      title: 'Recientes',
      icon: Icons.schedule,
      color: const Color(0xFF10B981),
      gradient: const LinearGradient(
        colors: [Color(0xFF10B981), Color(0xFF34D399)],
      ),
    ),
    FilterOption(
      type: FilterType.importantes,
      title: 'Importantes',
      icon: Icons.star,
      color: const Color(0xFFF59E0B),
      gradient: const LinearGradient(
        colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
      ),
    ),
    FilterOption(
      type: FilterType.trabajo,
      title: 'Trabajo',
      icon: Icons.business,
      color: const Color(0xFF8B5CF6),
      gradient: const LinearGradient(
        colors: [Color(0xFF8B5CF6), Color(0xFFA78BFA)],
      ),
    ),
    FilterOption(
      type: FilterType.personal,
      title: 'Personal',
      icon: Icons.person,
      color: const Color(0xFFEC4899),
      gradient: const LinearGradient(
        colors: [Color(0xFFEC4899), Color(0xFFF472B6)],
      ),
    ),
    FilterOption(
      type: FilterType.archivadas,
      title: 'Archivadas',
      icon: Icons.archive,
      color: const Color(0xFF6B7280),
      gradient: const LinearGradient(
        colors: [Color(0xFF6B7280), Color(0xFF9CA3AF)],
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      viewportFraction: 0.7,
      initialPage: 0,
    );
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          height: 50,
          margin: const EdgeInsets.only(top: 4, bottom: 4, left: 16, right: 8),
            child: PageView.builder(
              controller: _pageController,
              itemCount: _filters.length,
              onPageChanged: (index) {
                widget.onFilterChanged(_filters[index].type);
              },
              physics: const BouncingScrollPhysics(),
              padEnds: true,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = filter.type == widget.selectedFilter;
                
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double value = 0.0;
                    if (_pageController.position.haveDimensions) {
                      value = index - (_pageController.page ?? 0);
                      value = (1 - (value.abs() * 0.3)).clamp(0.0, 1.0);
                    }
                    
                    return Transform.scale(
                      scale: 0.75 + (0.25 * value),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: () {
                            widget.onFilterChanged(filter.type);
                            _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeOutCubic,
                            );
                          },
                          child: _FilterCard(
                            filter: filter,
                            isSelected: isSelected,
                            animationValue: value,
                          ),
                        ),
                      ),
                    );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class FilterOption {
  final FilterType type;
  final String title;
  final IconData icon;
  final Color color;
  final Gradient gradient;

  FilterOption({
    required this.type,
    required this.title,
    required this.icon,
    required this.color,
    required this.gradient,
  });
}

class _FilterCard extends StatefulWidget {
  final FilterOption filter;
  final bool isSelected;
  final double animationValue;

  const _FilterCard({
    required this.filter,
    required this.isSelected,
    required this.animationValue,
  });

  @override
  State<_FilterCard> createState() => _FilterCardState();
}

class _FilterCardState extends State<_FilterCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    if (widget.isSelected) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_FilterCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected && !oldWidget.isSelected) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isSelected ? _pulseAnimation.value : 1.0,
          child: GestureDetector(
            onTap: () {
              // El tap se maneja desde el PageView
            },
            child: Container(
              decoration: BoxDecoration(
                gradient: widget.isSelected
                    ? widget.filter.gradient
                    : LinearGradient(
                        colors: [
                          Colors.white,
                          Colors.grey[50]!,
                        ],
                      ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: widget.isSelected
                        ? widget.filter.color.withOpacity(0.4)
                        : Colors.black.withOpacity(0.1),
                    blurRadius: widget.isSelected ? 20 : 10,
                    offset: const Offset(0, 4),
                  ),
                  if (widget.isSelected)
                    BoxShadow(
                      color: widget.filter.color.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 8),
                    ),
                ],
                border: Border.all(
                  color: widget.isSelected
                      ? widget.filter.color
                      : Colors.grey.withOpacity(0.2),
                  width: widget.isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: widget.isSelected
                          ? Colors.white.withOpacity(0.2)
                          : widget.filter.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(
                      widget.filter.icon,
                      color: widget.isSelected
                          ? Colors.white
                          : widget.filter.color,
                      size: 12,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.filter.title,
                    style: TextStyle(
                      color: widget.isSelected
                          ? Colors.white
                          : widget.filter.color,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
