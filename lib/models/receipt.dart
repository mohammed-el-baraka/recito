import 'package:material_ui/material_ui.dart';

/// Expense categories supported by Recito.
enum ReceiptCategory {
  food,
  transport,
  shopping,
  bills,
  other;

  /// Human-readable category label.
  String get label => switch (this) {
        ReceiptCategory.food => 'Food',
        ReceiptCategory.transport => 'Transport',
        ReceiptCategory.shopping => 'Shopping',
        ReceiptCategory.bills => 'Bills',
        ReceiptCategory.other => 'Other',
      };

  /// Stable string key persisted in SQLite.
  String get storageKey => name;

  /// Material icon representing this category.
  IconData get icon => switch (this) {
        ReceiptCategory.food => Icons.restaurant_rounded,
        ReceiptCategory.transport => Icons.directions_car_rounded,
        ReceiptCategory.shopping => Icons.shopping_bag_rounded,
        ReceiptCategory.bills => Icons.receipt_long_rounded,
        ReceiptCategory.other => Icons.category_rounded,
      };

  /// Distinct calm accent color used in the breakdown bar and category badges.
  Color get color => switch (this) {
        ReceiptCategory.food => const Color(0xFF10B981),
        ReceiptCategory.transport => const Color(0xFF3B82F6),
        ReceiptCategory.shopping => const Color(0xFFF59E0B),
        ReceiptCategory.bills => const Color(0xFF8B5CF6),
        ReceiptCategory.other => const Color(0xFF64748B),
      };

  /// Resolves a persisted key into a [ReceiptCategory], defaulting to [other].
  static ReceiptCategory fromKey(String? key) {
    if (key == null) return ReceiptCategory.other;
    final normalized = key.trim().toLowerCase();
    for (final category in ReceiptCategory.values) {
      if (category.storageKey == normalized) {
        return category;
      }
    }
    return ReceiptCategory.other;
  }
}

/// Sentinel used by [Receipt.copyWith] to distinguish omitted vs explicit null.
const Object _unset = Object();

/// Local receipt record persisted in SQLite.
class Receipt {
  const Receipt({
    this.id,
    required this.merchant,
    required this.total,
    required this.currency,
    required this.category,
    required this.date,
    this.imagePath,
    this.notes,
  });

  final int? id;
  final String merchant;
  final double total;
  final String currency;
  final ReceiptCategory category;
  final DateTime date;
  final String? imagePath;
  final String? notes;

  /// Formats [date] as an ISO-8601 `YYYY-MM-DD` string for SQLite sorting.
  static String formatIsoDate(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Parses an ISO-8601 `YYYY-MM-DD` (or full ISO timestamp) string.
  static DateTime parseIsoDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed != null) {
      return DateTime(parsed.year, parsed.month, parsed.day);
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Serializes this receipt into a SQLite row map.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'merchant': merchant,
      'total': total,
      'currency': currency,
      'category': category.storageKey,
      'date': formatIsoDate(date),
      'image_path': imagePath,
      'notes': notes,
    };
  }

  /// Hydrates a [Receipt] from a SQLite row map.
  factory Receipt.fromMap(Map<String, Object?> map) {
    return Receipt(
      id: map['id'] as int?,
      merchant: (map['merchant'] as String?) ?? '',
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      currency: (map['currency'] as String?) ?? 'MAD',
      category: ReceiptCategory.fromKey(map['category'] as String?),
      date: parseIsoDate((map['date'] as String?) ?? ''),
      imagePath: map['image_path'] as String?,
      notes: map['notes'] as String?,
    );
  }

  /// Returns a modified copy of this receipt, allowing nullable fields to be cleared.
  Receipt copyWith({
    Object? id = _unset,
    String? merchant,
    double? total,
    String? currency,
    ReceiptCategory? category,
    DateTime? date,
    Object? imagePath = _unset,
    Object? notes = _unset,
  }) {
    return Receipt(
      id: identical(id, _unset) ? this.id : id as int?,
      merchant: merchant ?? this.merchant,
      total: total ?? this.total,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      date: date ?? this.date,
      imagePath: identical(imagePath, _unset)
          ? this.imagePath
          : imagePath as String?,
      notes: identical(notes, _unset) ? this.notes : notes as String?,
    );
  }
}
