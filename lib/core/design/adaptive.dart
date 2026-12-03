import 'dart:ui' show DisplayFeature, DisplayFeatureType, Size;

/// Responsive layout breakpoints.
///
/// Decisions are based on window size and display hinges rather than device models, so tablets and unfolded foldables
/// share one rule.
abstract final class AppAdaptive {
  /// Minimum width and height for a two-pane layout. A landscape phone stays single-pane because its height is short.
  static const twoPaneMin = 600.0;

  static bool isTwoPane(Size size) => size.width >= twoPaneMin && size.height >= twoPaneMin;

  /// X coordinate dividing the two panes. Aligns to a vertical hinge when present, otherwise centers within safe insets.
  static double splitX(Size size, List<DisplayFeature> features, {double leftInset = 0, double rightInset = 0}) {
    for (final feature in features) {
      final bounds = feature.bounds;
      final isVertical = bounds.height >= size.height - 1 && bounds.width < size.width / 2;
      if (feature.type != DisplayFeatureType.cutout && isVertical) return bounds.right;
    }
    return (leftInset + size.width - rightInset) / 2;
  }
}
