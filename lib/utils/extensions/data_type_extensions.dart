/// ════════════════════════════════════════════════════════════
///  Path-aware JSON Exception
/// ════════════════════════════════════════════════════════════
class JsonParseException implements Exception {
  JsonParseException(this.reason, {this.path = '', this.value});
  final String reason;
  final String path;
  final Object? value;

  /// Updates the path as the error bubbles up from nested objects or lists.
  JsonParseException _nestPath(String segment) {
    final newPath = path.isEmpty ? segment : (path.startsWith('[') ? '$segment$path' : '$segment.$path');
    return JsonParseException(reason, path: newPath, value: value);
  }

  @override
  String toString() => 'JsonParseException at `${path.isEmpty ? "(root)" : path}`: $reason';
}

/// ════════════════════════════════════════════════════════════
///  Professional JSON Reader Extension
/// ════════════════════════════════════════════════════════════
extension JsonReader on Map<String, dynamic> {
  // ── Core Scalars ──────────────────────────────────────────

  /// Accesses a required key. Throws if missing, null, or wrong type.
  T require<T>(String key) {
    final value = this[key];
    if (value == null) {
      throw JsonParseException(
        containsKey(key) ? 'is null' : 'is missing',
        path: key,
      );
    }
    return _coerceType<T>(value as Object, key);
  }

  /// Accesses an optional key. Returns null if missing or null.
  T? optional<T>(String key) {
    final value = this[key];
    if (value == null) return null;
    return _coerceType<T>(value as Object, key);
  }

  /// Accesses a key with a guaranteed non-null return.
  /// If the value is missing or null, it returns [defaultValue] if provided,
  /// otherwise it returns a sensible type-based default (e.g. '' for String, 0 for int).
  T withDefault<T>(String key, [T? defaultValue]) {
    final value = this[key];
    if (value == null) {
      return defaultValue ?? _getTypeDefault<T>();
    }
    try {
      return _coerceType<T>(value as Object, key);
    } on Exception catch (_) {
      return defaultValue ?? _getTypeDefault<T>();
    }
  }

  // ── Complex Types (Models & Lists) ────────────────────────

  /// Parses a nested Map into a Model.
  T requireObject<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final map = require<Map<String, dynamic>>(key);
    try {
      return fromJson(map);
    } on JsonParseException catch (e) {
      throw e._nestPath(key);
    }
  }

  T? optionalObject<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (this[key] == null) return null;
    return requireObject<T>(key, fromJson);
  }

  /// Parses a List of Maps into a List of Models.
  List<T> requireModelList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final rawList = require<List<dynamic>>(key);
    final result = <T>[];

    for (var i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is! Map<String, dynamic>) {
        throw JsonParseException(
          'Expected object but got ${item.runtimeType}',
          path: '$key[$i]',
        );
      }
      try {
        result.add(fromJson(item));
      } on JsonParseException catch (e) {
        throw e._nestPath('$key[$i]');
      }
    }
    return result;
  }

  List<T>? optionalModelList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (this[key] == null) return null;
    return requireModelList<T>(key, fromJson);
  }

  // ── Specialized Parsers ───────────────────────────────────

  DateTime requireDate(String key) => _parseDateTime(require(key), key);

  DateTime? optionalDate(String key) {
    final value = this[key];
    if (value == null || (value is String && value.trim().isEmpty)) return null;
    return _parseDateTime(value as Object, key);
  }

  T requireEnum<T extends Enum>(String key, List<T> values) {
    final name = require<String>(key);
    try {
      return values.firstWhere((v) => v.name == name);
    } on Exception catch (_) {
      final allowed = values.map((e) => e.name).join(', ');
      throw JsonParseException(
        "'$name' is not valid. Use one of: [$allowed]",
        path: key,
      );
    }
  }
}

/// ════════════════════════════════════════════════════════════
///  Internal Type Coercion Helpers (Split for Clarity)
/// ════════════════════════════════════════════════════════════

T _coerceType<T>(Object value, String key) {
  if (value is T) return value as T;

  if (T == num) return _toNum(value, key) as T;
  if (T == int) return _toInt(value, key) as T;
  if (T == double) return _toDouble(value, key) as T;
  if (T == bool) return _toBool(value, key) as T;
  if (T == String) return _toString(value, key) as T;

  throw JsonParseException(
    'Expected type $T but received ${value.runtimeType}',
    path: key,
  );
}

T _getTypeDefault<T>() {
  if (T == String) return '' as T;
  if (T == int) return 0 as T;
  if (T == double) return 0.0 as T;
  if (T == num) return 0 as T;
  if (T == bool) return false as T;
  if (T == List) return <T>[] as T;
  throw JsonParseException(
    'No default value defined for type $T. Please provide a defaultValue explicitly.',
  );
}

num _toNum(Object v, String key) {
  if (v is num) return v;
  if (v is String) {
    return num.tryParse(v) ?? (throw JsonParseException('Invalid numeric string "$v"', path: key));
  }
  throw JsonParseException('Cannot convert ${v.runtimeType} to num', path: key);
}

int _toInt(Object v, String key) {
  if (v is num) return v.toInt();
  if (v is String) {
    return int.tryParse(v) ?? (throw JsonParseException('Invalid integer string "$v"', path: key));
  }
  throw JsonParseException('Cannot convert ${v.runtimeType} to int', path: key);
}

double _toDouble(Object v, String key) {
  if (v is num) return v.toDouble();
  if (v is String) {
    return double.tryParse(v) ?? (throw JsonParseException('Invalid double string "$v"', path: key));
  }
  throw JsonParseException(
    'Cannot convert ${v.runtimeType} to double',
    path: key,
  );
}

bool _toBool(Object v, String key) {
  if (v is bool) return v;
  if (v is num) return v != 0; // Supports 0/1 logic
  if (v is String) {
    final s = v.toLowerCase().trim();
    if (s == 'true') return true;
    if (s == 'false') return false;
  }
  throw JsonParseException('Cannot convert value to boolean', path: key);
}

String _toString(Object v, String key) {
  if (v is num || v is bool) return v.toString();
  throw JsonParseException(
    'Refusing to stringify complex type ${v.runtimeType}',
    path: key,
  );
}

DateTime _parseDateTime(Object v, String key) {
  if (v is DateTime) return v;
  if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
  if (v is String) {
    return DateTime.tryParse(v) ?? (throw JsonParseException('Invalid date format "$v"', path: key));
  }
  throw JsonParseException('Unsupported date type ${v.runtimeType}', path: key);
}
/////===========================================================
/// example
///   
/// 
/*
import 'json_reader.dart'; // your final extension file

// ── Enum used by requireEnum / optionalEnum ──────────────────
enum DealerTier { bronze, silver, gold }

// ── Leaf model: shows scalars inside a nested object ─────────
class Address {
  Address({required this.zip, this.line2});
  final int zip;
  final String? line2;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        zip: json.require<int>('zip'),          // require<T>
        line2: json.optional<String>('line2'),  // optional<T>
      );

  Map<String, dynamic> toJson() => {'zip': zip, 'line2': line2};
}

// ── Element model for the model-list helpers ─────────────────
class Item {
  Item({required this.sku, required this.price});
  final String sku;
  final double price;

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        sku: json.require<String>('sku'),       // require<T>
        price: json.require<double>('price'),   // require<T> (int→double safe)
      );

  Map<String, dynamic> toJson() => {'sku': sku, 'price': price};
}

// ── Top model: touches ALL twelve methods ────────────────────
class Dealer {
  Dealer({
    required this.id,
    required this.name,
    this.email,
    required this.creditLimit,
    required this.isActive,
    required this.tier,
    this.fallbackTier,
    this.lastOrderAt,
    required this.createdAt,
    required this.address,
    this.billingAddress,
    required this.items,
    this.archivedItems,
    required this.tags,
    this.aliases,
  });

  final int id;
  final String name;
  final String? email;
  final double creditLimit;
  final bool isActive;
  final DealerTier tier;
  final DealerTier? fallbackTier;
  final DateTime? lastOrderAt;
  final DateTime createdAt;
  final Address address;
  final Address? billingAddress;
  final List<Item> items;
  final List<Item>? archivedItems;
  final List<String> tags;
  final List<String>? aliases;

  factory Dealer.fromJson(Map<String, dynamic> json) => Dealer(
        // 1. require<T>           — scalar, throws if missing/null
        id: json.require<int>('id'),
        name: json.require<String>('name'),
        creditLimit: json.require<double>('credit_limit'),
        isActive: json.require<bool>('is_active'),

        // 2. optional<T>          — scalar, null if absent
        email: json.optional<String>('email'),

        // 3. requireEnum<T>       — maps String → enum by .name
        tier: json.requireEnum('tier', DealerTier.values),

        // 4. optionalEnum<T>      — null if absent
        fallbackTier: json.optionalEnum('fallback_tier', DealerTier.values),

        // 5. requireDate          — ISO String / DateTime / epoch-millis int
        createdAt: json.requireDate('created_at'),

        // 6. optionalDate         — null if absent OR empty string
        lastOrderAt: json.optionalDate('last_order_at'),

        // 7. requireObject<T>     — nested model
        address: json.requireObject('address', Address.fromJson),

        // 8. optionalObject<T>    — nested model, null if absent
        billingAddress: json.optionalObject('billing_address', Address.fromJson),

        // 9. requireModelList<T>  — list of models
        items: json.requireModelList('items', Item.fromJson),

        // 10. optionalModelList<T> — list of models, null if absent
        archivedItems: json.optionalModelList('archived_items', Item.fromJson),

        // 11. requireList<E>      — list of scalars
        tags: json.requireList<String>('tags'),

        // 12. optionalList<E>     — list of scalars, null if absent
        aliases: json.optionalList<String>('aliases'),
      );
}

void main() {
  // ── Happy path: every field present, mixed-but-valid types ──
  final raw = {
    'id': '101',                              // String → int (coerced)
    'name': 'Moltera North',
    'email': 'north@moltera.com',
    'credit_limit': 5,                        // int → double (safe)
    'is_active': 1,                           // 0/1 → bool
    'tier': 'gold',
    // 'fallback_tier' absent          → optionalEnum returns null
    'created_at': '2026-01-15T10:30:00Z',     // ISO string
    'last_order_at': '',                      // empty → optionalDate null
    'address': {'zip': '370001', 'line2': null},
    // 'billing_address' absent        → optionalObject returns null
    'items': [
      {'sku': 'TILE-A', 'price': 12.5},
      {'sku': 'TILE-B', 'price': 9},          // int price → double
    ],
    // 'archived_items' absent         → optionalModelList returns null
    'tags': ['premium', 'wholesale'],
    // 'aliases' absent                → optionalList returns null
  };

  final dealer = Dealer.fromJson(raw);
  print('${dealer.name} • tier=${dealer.tier.name} • '
      'limit=${dealer.creditLimit} • items=${dealer.items.length} • '
      'fallback=${dealer.fallbackTier} • billing=${dealer.billingAddress}');
  // → Moltera North • tier=gold • limit=5.0 • items=2 • fallback=null • billing=null

  // ── The payoff: a deep error reports its exact path ─────────
  final bad = Map<String, dynamic>.from(raw)
    ..['items'] = [
      {'sku': 'TILE-A', 'price': 12.5},
      {'sku': 'TILE-B', 'price': 'oops'},     // not numeric, index 1
    ];

  try {
    Dealer.fromJson(bad);
  } on JsonError catch (e) {
    print(e); // → JsonError at `items[1].price`: cannot convert String "oops" to double
  }
}

 */
