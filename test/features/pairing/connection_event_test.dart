import 'package:air_remote/features/pairing/presentation/bloc/connection_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/helpers.dart';

void main() {
  test('events compare by value', () {
    expect(
      const ConnectionRequested(testHost),
      const ConnectionRequested(testHost),
    );
    expect(const ConnectionRequested(testHost).props, [testHost]);
    expect(const ConnectionConfirmed().props, isEmpty);
    expect(const ConnectionCancelled(), const ConnectionCancelled());
    expect(const DisconnectionRequested(), const DisconnectionRequested());
  });
}
