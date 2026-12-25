import 'package:kahve_core/kahve_core.dart';
import 'package:test/test.dart';

BrewStep _s(StepTrigger t, {double? g, int? s}) =>
    BrewStep(title: 'x', trigger: t, targetWaterG: g, durationS: s);

TimerView _v(int i, int ms, {bool finished = false}) => TimerView(
  stepIndex: i,
  stepCount: 9,
  stepElapsedMs: ms,
  totalElapsedMs: ms,
  stepRemainingMs: null,
  paused: false,
  finished: finished,
  waitingForConfirm: false,
  canUndoSkip: false,
);

void main() {
  final v60 = [
    _s(StepTrigger.weight, g: 30, s: 10),
    _s(StepTrigger.time, g: 30, s: 35),
    _s(StepTrigger.weight, g: 150, s: 30),
    _s(StepTrigger.time, g: 150, s: 15),
    _s(StepTrigger.weight, g: 250, s: 30),
    _s(StepTrigger.confirm, g: 250),
  ];

  test('dökme temposu: adımın yarısında hedefin yarısı (KHV-HMI-001)', () {
    expect(brewLevel(BrewMethod.v60, v60, _v(0, 5000)).waterG, 15);
    expect(brewLevel(BrewMethod.v60, v60, _v(2, 15000)).waterG, 90);
    expect(
      brewLevel(BrewMethod.v60, v60, _v(1, 5000)).waterG,
      isNull,
      reason: 'beklerken tempo yok',
    );
  });

  test('süzmede seviye hiç geri gitmez, adım geçişinde sıçramaz ve dolu '
      'biter (KHV-HMI-001)', () {
    var last = 0.0;
    for (final (i, s) in v60.indexed) {
      final end = (s.durationS ?? 45) * 1000;
      for (var ms = 0; ms <= end; ms += 500) {
        final l = brewLevel(BrewMethod.v60, v60, _v(i, ms)).level;
        expect(l, greaterThanOrEqualTo(last - 1e-9), reason: '$i $ms');
        expect(l - last, lessThan(0.05), reason: '$i $ms');
        last = l;
      }
    }
    expect(last, closeTo(1, 1e-9));
  });

  test('bağlı terazi varsa tahmin değil ölçüm (KHV-FR-SCL-004)', () {
    final b = brewLevel(BrewMethod.v60, v60, _v(2, 0), liveG: 100);
    expect(b.waterG, 100);
    expect(b.level, closeTo((30 + 35) / 250, 1e-9));
    expect(brewLevel(BrewMethod.v60, v60, _v(2, 0), liveG: 900).level, 0.56);
  });

  test('AeroPress bastırırken hazne boşalır (KHV-HMI-001)', () {
    final a = [
      _s(StepTrigger.weight, g: 225, s: 15),
      _s(StepTrigger.time, g: 225, s: 60),
      _s(StepTrigger.time, g: 225, s: 25),
      _s(StepTrigger.confirm),
    ];
    double l(int i, int ms) =>
        brewLevel(BrewMethod.aeropress, a, _v(i, ms)).level;
    expect(l(1, 30000), 1);
    expect(l(2, 12500), 0.5);
    expect(l(3, 0), 0);
  });

  test('su hedefi olmayan yöntem adımlarla ilerler (KHV-HMI-001)', () {
    final cezve = [for (var i = 0; i < 4; i++) _s(StepTrigger.confirm)];
    expect(brewLevel(BrewMethod.turkish, cezve, _v(2, 0)).level, 0.5);
    final makine = [
      _s(StepTrigger.confirm),
      _s(StepTrigger.time, s: 300),
      _s(StepTrigger.confirm),
    ];
    double m(int i, int ms) =>
        brewLevel(BrewMethod.dripMachine, makine, _v(i, ms)).level;
    expect(m(0, 9000), 0);
    expect(m(1, 150000), 0.5);
    expect(m(2, 0), 1);
    expect(brewLevel(BrewMethod.v60, v60, _v(5, 0, finished: true)).level, 1);
    expect(brewLevel(BrewMethod.v60, const [], _v(0, 0)).level, 0);
  });

  test('dökme temposu yorumu: geride, uygun, önde (KHV-FR-SCL-004)', () {
    expect(pourPace(liveG: 80, expectedG: 100), PourPace.slow);
    expect(pourPace(liveG: 107, expectedG: 100), PourPace.good);
    expect(pourPace(liveG: 109, expectedG: 100), PourPace.fast);
    expect(pourPace(liveG: 4, expectedG: 0), PourPace.good);
  });
}
