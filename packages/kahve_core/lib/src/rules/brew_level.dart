import 'dart:math' as math;

import '../model/brew_method.dart';
import '../model/recipe.dart';
import 'brew_timer.dart';

/// Demlemenin görünen hâli: şu ana kadar dökülen su ve sahnedeki kahvenin
/// seviyesi (KB-047, KHV-HMI-001).
class BrewLevel {
  /// Oluşturur.
  const BrewLevel({required this.level, this.waterG});

  /// Sahnedeki sıvı seviyesi, 0 (boş) ile 1 (tarif tamam) arası.
  final double level;

  /// Bu an dökülmüş olması gereken su (g); bağlı terazi varsa ölçülen
  /// değer. Dökme adımı değilse veya tempo bilinmiyorsa `null`.
  final double? waterG;
}

/// Süresi yazmayan adımın sahnede tamamlanma süresi (s).
const _nominalStepS = 45;

/// Tarifin ve zamanlayıcının anlık hâlinden [BrewLevel] hesaplar.
///
/// [liveG] bağlı terazinin okumasıdır; verilirse seviye tahminle değil
/// ölçülen ağırlıkla ilerler. Süzmeli yöntemlerde (V60, Chemex) sürahi
/// dökülenin gerisinden gelir: dökerken yarısı, beklerken kalanı iner.
BrewLevel brewLevel(
  BrewMethod method,
  List<BrewStep> steps,
  TimerView view, {
  double? liveG,
}) {
  if (steps.isEmpty) return const BrewLevel(level: 0);
  if (view.finished) return const BrewLevel(level: 1);
  final i = view.stepIndex.clamp(0, steps.length - 1);
  final step = steps[i];
  final duration = step.durationS;
  final done =
      (view.stepElapsedMs / 1000 / math.max(1, duration ?? _nominalStepS))
          .clamp(0.0, 1.0);
  final total = steps.fold(0.0, (m, s) => math.max(m, s.targetWaterG ?? 0));

  if (total <= 0) {
    // Su hedefi olmayan yöntemler: süreli adımlar süresi kadar yer tutar;
    // hiç süre yoksa (cezve, moka pot) adımlar eşittir.
    final timed = steps.any((s) => (s.durationS ?? 0) > 0);
    double weight(BrewStep s) => timed ? (s.durationS ?? 0).toDouble() : 1;
    final all = steps.fold(0.0, (m, s) => m + weight(s));
    final before = steps.take(i).fold(0.0, (m, s) => m + weight(s));
    return BrewLevel(level: ((before + weight(step) * done) / all).clamp(0, 1));
  }

  final previous = steps
      .take(i)
      .fold(0.0, (m, s) => math.max(m, s.targetWaterG ?? 0));
  final target = step.targetWaterG ?? previous;
  final pouring = step.trigger == StepTrigger.weight && target > previous;
  final water = pouring
      ? (liveG ?? previous + (target - previous) * done).clamp(0.0, total)
      : target;
  final shown = pouring && (liveG != null || duration != null) ? water : null;

  final double inVessel;
  if (method == BrewMethod.v60 || method == BrewMethod.chemex) {
    // Son dökmenin yarısı hâlâ filtrede.
    final pours = steps
        .take(i)
        .where((s) => s.trigger == StepTrigger.weight)
        .map((s) => s.targetWaterG ?? 0)
        .toList();
    final beforeLast = pours.length > 1 ? pours[pours.length - 2] : 0.0;
    inVessel = pouring
        ? previous + math.max(0, water - previous) / 2
        : (beforeLast + target) / 2 + (target - beforeLast) / 2 * done;
  } else if (method == BrewMethod.aeropress && !pouring) {
    // Dökmeden sonraki süreli adımların sonuncusu bastırmadır: kahve
    // hazneden bardağa iner.
    final lastPour = steps.lastIndexWhere(
      (s) => s.trigger == StepTrigger.weight,
    );
    final press = steps.lastIndexWhere((s) => s.trigger == StepTrigger.time);
    final hasPress =
        steps
            .skip(lastPour + 1)
            .where((s) => s.trigger == StepTrigger.time)
            .length >
        1;
    inVessel = hasPress && i >= press
        ? total * (i == press ? 1 - done : 0)
        : water;
  } else {
    inVessel = water;
  }
  return BrewLevel(level: (inVessel / total).clamp(0, 1), waterG: shown);
}

/// Dökme temposu (KB-047).
enum PourPace {
  /// Hedefin gerisinde.
  slow,

  /// Uygun.
  good,

  /// Hedefin önünde.
  fast,
}

/// Ölçülen ağırlığın beklenen tempoya göre durumu; pay 5 g veya beklenenin
/// %8'i, hangisi büyükse.
PourPace pourPace({required double liveG, required double expectedG}) {
  final slack = math.max(5, expectedG * 0.08);
  final d = liveG - expectedG;
  return d > slack
      ? PourPace.fast
      : d < -slack
      ? PourPace.slow
      : PourPace.good;
}
