import 'package:flutter_test/flutter_test.dart';
import 'package:pakistanone/features/islamic/services/tasbeeh_state.dart';

void main() {
  test('week includes seven local calendar days, excluding old and future records', () {
    final state = TasbeehState();
    state.records = [
      {'date': '2026-10-06T23:59:00'},
      {'date': '2026-09-30T00:00:00'},
      {'date': '2026-09-29T23:59:00'},
      {'date': '2026-10-07T00:00:00'},
      {'date': 'invalid'},
    ];
    expect(state.weeklyRecords(now: DateTime(2026, 10, 6, 9)).length, 2);
  });
  test('deleting past record preserves counter and persists deletion', () {
    final state = TasbeehState()..increment();
    final previous = state.sessionId;
    state.reset(); state.sessionId = 'next'; state.increment();
    state.deleteRecord(previous);
    expect(state.count, 1);
    final loaded = TasbeehState.fromJson(state.toJson());
    expect(loaded.records.length, 1);
    expect(loaded.records.single['id'], 'next');
  });
  test('deleting active record resets count and next tap creates a fresh record', () {
    final state = TasbeehState()..increment();
    final id = state.sessionId;
    state.deleteRecord(id);
    expect(state.count, 0); expect(state.records, isEmpty);
    state.increment();
    expect(state.records.single['count'], 1);
    expect(state.records.single['id'], isNot(id));
    state.clearRecords();
    expect(state.records, isEmpty); expect(state.count, 0);
  });
  test('weekly history is not silently truncated at 100 sessions', () {
    final state = TasbeehState();
    for (var i = 0; i < 110; i++) {
      state.sessionId = 'session_$i'; state.increment(); state.reset();
    }
    expect(state.records.length, 110);
    expect(TasbeehState.fromJson(state.toJson()).records.length, 110);
  });
}
