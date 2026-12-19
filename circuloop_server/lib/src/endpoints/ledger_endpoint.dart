import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/ledger_service.dart';

class LedgerEndpoint extends Endpoint {
  Future<LedgerSubmitResult> submit(
    Session session,
    ByteData signedMessage,
  ) {
    final bytes = signedMessage.buffer.asUint8List(
      signedMessage.offsetInBytes,
      signedMessage.lengthInBytes,
    );
    return LedgerService.accept(session, bytes);
  }
}
