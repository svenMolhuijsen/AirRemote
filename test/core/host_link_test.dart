import 'package:air_remote/core/connection/host_link.dart';
import 'package:air_remote/features/pairing/domain/entities/pairing_prompt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a link is read back by name, Bluetooth when unknown', () {
    expect(HostLink.fromName('wifi'), HostLink.wifi);
    expect(HostLink.fromName(null), HostLink.bluetooth);
    expect(HostLink.fromName('carrier pigeon'), HostLink.bluetooth);
  });

  test('prompts compare by value', () {
    // Non-const on purpose: builds them at runtime, so the constructors run.
    // ignore: prefer_const_constructors
    expect(NoPrompt(), const NoPrompt());
    // Non-const on purpose, as above.
    // ignore: prefer_const_constructors
    expect(EnterCode(), const EnterCode());
    expect(const CompareCode('1').props, ['1']);
  });
}
