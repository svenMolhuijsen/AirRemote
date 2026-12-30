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
    // Non-const on purpose: builds the events at runtime, so the
    // constructors run.
    // ignore: prefer_const_constructors
    expect(ConnectionConfirmed(), const ConnectionConfirmed());
    // Non-const on purpose, as above.
    // ignore: prefer_const_constructors
    expect(ConnectionCancelled(), const ConnectionCancelled());
    // Non-const on purpose, as above.
    // ignore: prefer_const_constructors
    expect(DisconnectionRequested(), const DisconnectionRequested());
    // Non-const on purpose, as above.
    // ignore: prefer_const_constructors
    expect(BluetoothSettingsRequested(), const BluetoothSettingsRequested());
    // Non-const on purpose, as above.
    // ignore: prefer_const_constructors
    expect(IncomingConnectionsWatched(), const IncomingConnectionsWatched());
    expect(const ConnectionCodeEntered('A').props, ['A']);
  });
}
