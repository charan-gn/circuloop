/// CircuLoop wire codec (Part A).
///
/// Pure Dart (no Flutter, no Serverpod). A frame is at most 198 bytes:
///
/// ```
/// ver(1)=1 | type(1) | flags(1) | ts u32 | fromId(8) | [toId(8)]
/// | bodyLen(1) | body(bodyLen) | signature(64, raw r||s P-256)
/// ```
///
/// `msgId` is the first 12 bytes of SHA-256 over every byte before the
/// signature. Signatures are ECDSA P-256/SHA-256 in raw `r || s` form; DER
/// signatures are rejected at the frame boundary.
library;

export 'src/constants.dart';
export 'src/crypto.dart';
export 'src/hex.dart';
export 'src/message.dart';
