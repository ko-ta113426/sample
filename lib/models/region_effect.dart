enum RegionType { row, column, block }

/// A transient visual effect fired when a row, column or 3x3 block
/// becomes fully and correctly filled.
class RegionEffect {
  final RegionType type;
  final int index;
  final int id;

  RegionEffect({required this.type, required this.index, required this.id});
}
