import 'package:flutter/material.dart';
import 'package:service_pilot/core/theme/app_theme.dart';
import 'package:service_pilot/features/services/models/category_model.dart';

/// Home categories as a bento grid: the first category spans the full width
/// and the rest sit two to a row. A last odd category also spans the row.
///
/// Two columns, not three, so a long or Khmer name never breaks mid-word.
/// Each tile gets the next [AppTheme.categoryTones] entry, so neighbours
/// never share a tint.
class CategoryTileGrid extends StatelessWidget {
  const CategoryTileGrid({
    super.key,
    required this.categories,
    required this.onSelected,
  });

  final List<CategoryModel> categories;
  final ValueChanged<CategoryModel> onSelected;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    CategoryTile tile(int index, {bool featured = false}) {
      final category = categories[index];
      return CategoryTile(
        key: Key('home_category_${category.id}'),
        category: category,
        tone: AppTheme.categoryTones[index % AppTheme.categoryTones.length],
        featured: featured,
        onTap: () => onSelected(category),
      );
    }

    final rows = <Widget>[];
    if (categories.isNotEmpty) rows.add(tile(0, featured: true));
    for (var i = 1; i < categories.length; i += 2) {
      final hasPair = i + 1 < categories.length;
      rows.add(
        hasPair
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tile(i)),
                    const SizedBox(width: _gap),
                    Expanded(child: tile(i + 1)),
                  ],
                ),
              )
            : tile(i, featured: true),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: _gap),
          rows[i],
        ],
      ],
    );
  }
}

/// One category as a flat tinted tile: the name at the top-left and the
/// category icon on a darker arc in the bottom-right corner.
///
/// A [featured] tile spans the row and also shows the popular services.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.tone,
    required this.onTap,
    this.featured = false,
  });

  final CategoryModel category;
  final CategoryTone tone;
  final VoidCallback onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final examples = category.popularServices.isEmpty
        ? category.description
        : category.popularServices.take(3).join(' · ');
    final arc = featured ? 208.0 : 132.0;

    return Semantics(
      button: true,
      child: Material(
        color: tone.fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          side: BorderSide(color: tone.arc),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          focusColor: AppTheme.primary.withValues(alpha: 0.16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: featured ? 128 : 124),
            child: Stack(
              children: [
                Positioned(
                  right: -arc * 0.3,
                  bottom: -arc * 0.44,
                  child: Container(
                    width: arc,
                    height: arc,
                    decoration: BoxDecoration(
                      color: tone.arc,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: featured ? 28 : 12,
                  bottom: featured ? 16 : 10,
                  child: ExcludeSemantics(
                    child: Icon(
                      category.iconData,
                      size: featured ? 56 : 36,
                      color: tone.ink,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    featured ? 16 : 14,
                    12,
                    featured ? 132 : 14,
                    featured ? 16 : 60,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: AppTheme.text(
                          size: featured ? 17 : 15,
                          weight: FontWeight.w700,
                          color: AppTheme.browseInk,
                          height: 1.4,
                        ),
                      ),
                      if (featured && examples.trim().isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          examples,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.text(
                            size: 13.5,
                            color: AppTheme.browseSecondary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
