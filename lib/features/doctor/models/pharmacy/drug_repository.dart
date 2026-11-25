import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'drug_model.dart';

/// مصدر بيانات الأدوية. الـ Cubit بيتعامل مع الواجهة دي بس، فنقدر نبدّل
/// [AssetDrugRepository] بـ ApiDrugRepository (backend) من غير ما نلمس الـ Cubit.
abstract class DrugRepository {
  /// تحميل الداتا في الخلفية (اختياري، لتسريع أول بحث).
  Future<void> warmUp();

  /// بحث بالاسم (عربي/إنجليزي) أو المادة الفعالة، مع فلتر التصنيف.
  /// بحث فاضي + تصنيف "الكل" = قايمة فاضية (مش هنعرض 25 ألف دواء).
  Future<List<DrugModel>> search(
    String query, {
    DrugCategory category = DrugCategory.all,
    int limit = 40,
  });

  /// بدائل بنفس المادة الفعالة (الأرخص أولًا). التركيز والشكل الدوائي
  /// مش مضمونين، فلازم الدكتور/الصيدلي يراجعهم.
  Future<List<DrugModel>> alternativesFor(DrugModel drug, {int limit = 20});
}

/// توحيد النص للبحث: حروف صغيرة، من غير تشكيل، وأ/إ/آ=ا، ة=ه، ى=ي.
String normalizeSearch(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[ً-ْـ]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

// ── كلمات مفتاحية للتصنيف (اضبطيها بعد ما تشوفي قيم drug_class الفعلية) ──
const _antibioticWords = [
  'antibiotic', 'antibacterial', 'penicillin', 'cephalosporin', 'macrolide',
  'quinolone', 'tetracycline', 'aminoglycoside', 'carbapenem', 'sulfonamide',
  'amoxicillin', 'azithromycin', 'ciprofloxacin', 'cef', 'floxacin', 'mycin',
  'cillin',
];
const _chronicWords = [
  'antihypertensive', 'hypertension', 'beta blocker', 'beta-blocker',
  'ace inhibitor', 'angiotensin', 'calcium channel', 'diuretic',
  'antidiabetic', 'diabet', 'hypoglycemic', 'insulin', 'metformin',
  'sulfonylurea', 'bisoprolol', 'amlodipine',
];
const _painWords = [
  'analgesic', 'nsaid', 'anti-inflammatory', 'antiinflammatory', 'antipyretic',
  'paracetamol', 'ibuprofen', 'diclofenac', 'pain',
];

Set<DrugCategory> _classify(String text) {
  bool any(List<String> words) => words.any(text.contains);
  return {
    if (any(_antibioticWords)) DrugCategory.antibiotic,
    if (any(_chronicWords)) DrugCategory.chronic,
    if (any(_painWords)) DrugCategory.pain,
  };
}

class _Entry {
  const _Entry({
    required this.drug,
    required this.key,
    required this.nameEnKey,
    required this.nameArKey,
    required this.sciKey,
    required this.categories,
  });

  final DrugModel drug;

  /// نص البحث الموحّد (اسم إنجليزي + عربي + مادة فعالة).
  final String key;
  final String nameEnKey;
  final String nameArKey;
  final String sciKey;
  final Set<DrugCategory> categories;
}

/// بيتنفذ في isolate (ملف 7MB+).
List<_Entry> _parseDrugs(String raw) {
  final list = jsonDecode(raw) as List;
  final seen = <String, int>{};
  final drugs = <DrugModel>[];

  for (final e in list) {
    if (e is! Map) continue;
    final base = DrugModel.fromJson(Map<String, dynamic>.from(e));
    if (base.nameEn.isEmpty && base.nameAr.isEmpty) continue;
    final baseId =
        '${normalizeSearch(base.nameEn)}|${normalizeSearch(base.manufacturer)}';
    final n = seen[baseId] = (seen[baseId] ?? 0) + 1;
    drugs.add(base.copyWith(id: n == 1 ? baseId : '$baseId#$n'));
  }

  // عدد الأسماء التجارية المختلفة لكل مادة فعالة (لحساب عدد البدائل).
  final namesBySci = <String, Set<String>>{};
  for (final d in drugs) {
    final sci = normalizeSearch(d.scientificName);
    if (sci.isEmpty) continue;
    (namesBySci[sci] ??= <String>{}).add(normalizeSearch(d.nameEn));
  }

  return drugs.map((d) {
    final sci = normalizeSearch(d.scientificName);
    final nameEn = normalizeSearch(d.nameEn);
    final nameAr = normalizeSearch(d.nameAr);
    final count = sci.isEmpty ? 0 : max(0, namesBySci[sci]!.length - 1);
    return _Entry(
      drug: d.copyWith(alternativesCount: count),
      key: '$nameEn $nameAr $sci',
      nameEnKey: nameEn,
      nameArKey: nameAr,
      sciKey: sci,
      categories: _classify(normalizeSearch('${d.drugClass} ${d.scientificName}')),
    );
  }).toList();
}

/// يقرأ egyptian-drugs.json من الـ assets ويبحث في الذاكرة.
///
/// حطي الملف في `assets/data/egyptian-drugs.json` وضيفيه في pubspec.yaml.
class AssetDrugRepository implements DrugRepository {
  AssetDrugRepository({Future<String> Function()? loadRaw})
      : _loadRaw = loadRaw ?? (() => rootBundle.loadString(assetPath));

  static const assetPath = 'assets/data/egyptian-drugs.json';

  final Future<String> Function() _loadRaw;
  Future<List<_Entry>>? _future;

  Future<List<_Entry>> _dataset() => _future ??= _load();

  Future<List<_Entry>> _load() async {
    try {
      final raw = await _loadRaw();
      return await compute(_parseDrugs, raw);
    } catch (_) {
      _future = null; // نسمح بإعادة المحاولة
      rethrow;
    }
  }

  @override
  Future<void> warmUp() async {
    await _dataset();
  }

  @override
  Future<List<DrugModel>> search(
    String query, {
    DrugCategory category = DrugCategory.all,
    int limit = 40,
  }) async {
    final entries = await _dataset();
    final tokens =
        normalizeSearch(query).split(' ').where((t) => t.isNotEmpty).toList();
    if (tokens.isEmpty && category == DrugCategory.all) return const [];

    final hits = entries.where((e) {
      if (category != DrugCategory.all && !e.categories.contains(category)) {
        return false;
      }
      return tokens.every(e.key.contains);
    }).toList();

    final first = tokens.isEmpty ? '' : tokens.first;
    int score(_Entry e) =>
        (first.isNotEmpty &&
                (e.nameEnKey.startsWith(first) || e.nameArKey.startsWith(first)))
            ? 0
            : 1;
    hits.sort((a, b) {
      final s = score(a).compareTo(score(b));
      return s != 0 ? s : a.nameEnKey.compareTo(b.nameEnKey);
    });
    return hits.take(limit).map((e) => e.drug).toList();
  }

  @override
  Future<List<DrugModel>> alternativesFor(DrugModel drug,
      {int limit = 20}) async {
    final entries = await _dataset();
    final sci = normalizeSearch(drug.scientificName);
    if (sci.isEmpty) return const [];
    final ownName = normalizeSearch(drug.nameEn);

    final same = entries
        .where((e) => e.sciKey == sci && e.nameEnKey != ownName)
        .toList()
      ..sort((a, b) {
        final pa = a.drug.priceEgp, pb = b.drug.priceEgp;
        if (pa == null && pb == null) return a.nameEnKey.compareTo(b.nameEnKey);
        if (pa == null) return 1;
        if (pb == null) return -1;
        final c = pa.compareTo(pb);
        return c != 0 ? c : a.nameEnKey.compareTo(b.nameEnKey);
      });

    // نكرر الاسم التجاري مرة واحدة (الأرخص).
    final seen = <String>{};
    return [
      for (final e in same)
        if (seen.add(e.nameEnKey)) e.drug,
    ].take(limit).toList();
  }
}
