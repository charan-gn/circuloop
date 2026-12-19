/// Normative protocol constants for CircuLoop Part A.
///
/// See `docs/circuloop-design.md` in the repository root.
library;

// ------------------------------------------------------------------ limits
const int kProtocolVersion = 1;
const int kMaxMessageBytes = 198;
const int kMaxBodyBytes = 110;
const int kSignatureBytes = 64;
const int kActorIdBytes = 8;
const int kMsgIdBytes = 12;
const int kLotIdBytes = 12;

// Frame flags.
const int kFlagHasTo = 0x01;
const int kFlagLedgerSigned = 0x02;
const int kFlagReserved = 0xFC;

// ------------------------------------------------------------- type codes
// Existing v3 client message types.
const int kTypeAnnounce = 0x01;
const int kTypeListing = 0x10;
const int kTypeOrder = 0x11;
const int kTypeOrderAccept = 0x12;
const int kTypeOrderCancel = 0x13;
const int kTypeDelivered = 0x14;
const int kTypeBarterOffer = 0x15;
const int kTypeBarterAccept = 0x16;
const int kTypeTamperAlert = 0x20;
const int kTypeBatchRegister = 0x21;
const int kTypeBind = 0x23;

// Existing v3 ledger-signed message types.
const int kTypePriceTable = 0x40;
const int kTypePriceBeacon = 0x41;
const int kTypeReceipt = 0x42;
const int kTypeNotice = 0x43;

// Part A additions.
const int kTypeCheckpoint = 0x44;
const int kTypeLotCreate = 0x50;
const int kTypeLotHandover = 0x51;
const int kTypeLotReceive = 0x52;
const int kTypeLotSplit = 0x53;
const int kTypeLotMerge = 0x54;
const int kTypeLotProcess = 0x55;

const Map<int, String> kMessageTypeNames = {
  kTypeAnnounce: 'ANNOUNCE',
  kTypeListing: 'LISTING',
  kTypeOrder: 'ORDER',
  kTypeOrderAccept: 'ORDER_ACCEPT',
  kTypeOrderCancel: 'ORDER_CANCEL',
  kTypeDelivered: 'DELIVERED',
  kTypeBarterOffer: 'BARTER_OFFER',
  kTypeBarterAccept: 'BARTER_ACCEPT',
  kTypeTamperAlert: 'TAMPER_ALERT',
  kTypeBatchRegister: 'BATCH_REGISTER',
  kTypeBind: 'BIND',
  kTypePriceTable: 'PRICE_TABLE',
  kTypePriceBeacon: 'PRICE_BEACON',
  kTypeReceipt: 'RECEIPT',
  kTypeNotice: 'NOTICE',
  kTypeCheckpoint: 'CHECKPOINT',
  kTypeLotCreate: 'LOT_CREATE',
  kTypeLotHandover: 'LOT_HANDOVER',
  kTypeLotReceive: 'LOT_RECEIVE',
  kTypeLotSplit: 'LOT_SPLIT',
  kTypeLotMerge: 'LOT_MERGE',
  kTypeLotProcess: 'LOT_PROCESS',
};

const Set<int> kLedgerSignedTypes = {
  kTypePriceTable,
  kTypePriceBeacon,
  kTypeReceipt,
  kTypeNotice,
  kTypeCheckpoint,
};

const Set<int> kClientSignedTypes = {
  kTypeAnnounce,
  kTypeListing,
  kTypeOrder,
  kTypeOrderAccept,
  kTypeOrderCancel,
  kTypeDelivered,
  kTypeBarterOffer,
  kTypeBarterAccept,
  kTypeTamperAlert,
  kTypeBatchRegister,
  kTypeBind,
  kTypeLotCreate,
  kTypeLotHandover,
  kTypeLotReceive,
  kTypeLotSplit,
  kTypeLotMerge,
  kTypeLotProcess,
};

const Set<int> kLotTypes = {
  kTypeLotCreate,
  kTypeLotHandover,
  kTypeLotReceive,
  kTypeLotSplit,
  kTypeLotMerge,
  kTypeLotProcess,
};

String messageTypeName(int code) =>
    kMessageTypeNames[code] ?? '0x${code.toRadixString(16).padLeft(2, '0')}';

// --------------------------------------------------------- receipt status
const int kStatusAccepted = 0;
const int kStatusDuplicate = 1;
const int kStatusRejected = 2;
const int kStatusPending = 3;

const List<String> kStatusNames = ['accepted', 'duplicate', 'rejected', 'pending'];

// ---------------------------------------------------------- reject reasons
const int kReasonNone = 0;
const int kReasonBadFormat = 1;
const int kReasonBadSignature = 2;
const int kReasonUnknownActor = 3;
const int kReasonNotAuthorized = 4;
const int kReasonExpired = 5;
const int kReasonDependencyMissing = 6;
const int kReasonInsufficientQty = 7;
const int kReasonPriceOutOfBounds = 8;
const int kReasonSelfTrade = 9;
const int kReasonRateLimited = 10;
const int kReasonAlreadyFinal = 11;
const int kReasonActorSuspended = 12;
const int kReasonInvalidMaterial = 13;
const int kReasonInvalidCondition = 14;
const int kReasonInvalidGrade = 15;
const int kReasonInvalidContamination = 16;
const int kReasonGradeMismatch = 17;
const int kReasonInvalidProcess = 18;
const int kReasonInvalidSplit = 19;
const int kReasonMassBalanceViolation = 20;
const int kReasonMergeVarianceExceeded = 21;
const int kReasonYieldExceeded = 22;
const int kReasonIncompatibleMaterial = 23;
const int kReasonLotNotHeld = 24;
const int kReasonNotOwner = 25;
const int kReasonWrongReceiver = 26;
const int kReasonAlreadyConsumed = 27;
const int kReasonInvalidWeight = 28;
const int kReasonInvalidAddressing = 29;
const int kReasonInvalidMerge = 30;
const int kReasonDuplicateLot = 31;

const Map<int, String> kReasonNames = {
  kReasonNone: 'none',
  kReasonBadFormat: 'bad_format',
  kReasonBadSignature: 'bad_signature',
  kReasonUnknownActor: 'unknown_actor',
  kReasonNotAuthorized: 'not_authorized',
  kReasonExpired: 'expired',
  kReasonDependencyMissing: 'dependency_missing',
  kReasonInsufficientQty: 'insufficient_qty',
  kReasonPriceOutOfBounds: 'price_out_of_bounds',
  kReasonSelfTrade: 'self_trade',
  kReasonRateLimited: 'rate_limited',
  kReasonAlreadyFinal: 'already_final',
  kReasonActorSuspended: 'actor_suspended',
  kReasonInvalidMaterial: 'invalid_material',
  kReasonInvalidCondition: 'invalid_condition',
  kReasonInvalidGrade: 'invalid_grade',
  kReasonInvalidContamination: 'invalid_contamination',
  kReasonGradeMismatch: 'grade_mismatch',
  kReasonInvalidProcess: 'invalid_process',
  kReasonInvalidSplit: 'invalid_split',
  kReasonMassBalanceViolation: 'mass_balance_violation',
  kReasonMergeVarianceExceeded: 'merge_variance_exceeded',
  kReasonYieldExceeded: 'yield_exceeded',
  kReasonIncompatibleMaterial: 'incompatible_material',
  kReasonLotNotHeld: 'lot_not_held',
  kReasonNotOwner: 'not_owner',
  kReasonWrongReceiver: 'wrong_receiver',
  kReasonAlreadyConsumed: 'already_consumed',
  kReasonInvalidWeight: 'invalid_weight',
  kReasonInvalidAddressing: 'invalid_addressing',
  kReasonInvalidMerge: 'invalid_merge',
  kReasonDuplicateLot: 'duplicate_lot',
};

String reasonName(int code) => kReasonNames[code] ?? 'reason_$code';

// -------------------------------------------------------------- notice kinds
const int kNoticeOrderReceived = 1;
const int kNoticeOrderAccepted = 2;
const int kNoticeOrderCancelled = 3;
const int kNoticeDelivered = 4;
const int kNoticeTamper = 5;
const int kNoticeLotCreated = 16;
const int kNoticeLotHandover = 17;
const int kNoticeLotReceived = 18;
const int kNoticeLotSplit = 19;
const int kNoticeLotMerged = 20;
const int kNoticeLotProcessed = 21;
const int kNoticeRejected = 22;
const int kNoticePending = 23;

const Map<int, String> kNoticeKindNames = {
  kNoticeOrderReceived: 'ORDER_RECEIVED',
  kNoticeOrderAccepted: 'ORDER_ACCEPTED',
  kNoticeOrderCancelled: 'ORDER_CANCELLED',
  kNoticeDelivered: 'DELIVERED',
  kNoticeTamper: 'TAMPER',
  kNoticeLotCreated: 'LOT_CREATED',
  kNoticeLotHandover: 'LOT_HANDOVER',
  kNoticeLotReceived: 'LOT_RECEIVED',
  kNoticeLotSplit: 'LOT_SPLIT',
  kNoticeLotMerged: 'LOT_MERGED',
  kNoticeLotProcessed: 'LOT_PROCESSED',
  kNoticeRejected: 'REJECTED',
  kNoticePending: 'PENDING',
};

String noticeKindName(int code) => kNoticeKindNames[code] ?? 'notice_$code';

// --------------------------------------------------------------- enums/lists
const int kMaxWeightG = 0xFFFFFFFF;

/// Material ids 0..7. Names follow the existing CircuLoop material list.
const List<String> kMaterialNames = [
  'pet_plastic',
  'cardboard',
  'metal_scrap',
  'ewaste',
  'used_cooking_oil',
  'textiles',
  'furniture',
  'agri_residue',
];

/// Condition ids 0..2.
const List<String> kConditionNames = [
  'reusable',
  'repairable',
  'recycle_only',
];

/// Grade ids 1..4 (index 0 unused).
const List<String> kGradeNames = ['', 'A', 'B', 'C', 'D'];

/// Actor roles accepted by [ActorEndpoint.register].
const List<String> kRoleNames = [
  'generator',
  'collector',
  'processor',
  'recycler',
  'repairer',
  'remanufacturer',
  'municipal',
];

/// Processing routes, ids 1..7 (index 0 unused).
const List<String> kProcessNames = [
  '',
  'sort',
  'wash',
  'shred',
  'compost',
  'repair',
  'remanufacture',
  'recycle',
];

/// Process yield in basis points (1 bps = 0.01%). Output mass must satisfy
/// `sum(outputs) <= floor(inputWeightG * yieldBps / 10000)`.
const List<int> kProcessYieldBps = [0, 9500, 9000, 9800, 4000, 8000, 8000, 8500];

// Contamination bands (basis points; 10000 bps = 100%).
const int kContaminationMinBps = 0;
const int kContaminationMaxBps = 10000;
const int kGradeABandMaxBps = 500;
const int kGradeBBandMaxBps = 1500;
const int kGradeCBandMaxBps = 3000;

/// Returns grade id 1..4 for a valid contamination value in bps.
int gradeForContaminationBps(int bps) {
  if (bps <= kGradeABandMaxBps) return 1;
  if (bps <= kGradeBBandMaxBps) return 2;
  if (bps <= kGradeCBandMaxBps) return 3;
  return 4;
}

/// True when `contaminationBps` lies in the band of `grade` (1..4).
bool gradeMatchesContamination(int grade, int contaminationBps) {
  if (grade < 1 || grade > 4) return false;
  if (contaminationBps < kContaminationMinBps ||
      contaminationBps > kContaminationMaxBps) {
    return false;
  }
  return gradeForContaminationBps(contaminationBps) == grade;
}

/// Merge tolerance: output mass must be within +/- 0.50% (50 bps) of the sum
/// of input masses, with a 1 gram minimum allowance.
const int kMergeToleranceBps = 50;

int mergeToleranceG(int sumG) {
  final scaled = (sumG * kMergeToleranceBps) ~/ 10000;
  return scaled < 1 ? 1 : scaled;
}

/// Maximum number of pending retries before a pending message is rejected.
const int kMaxPendingRetries = 5;

/// Hard cap on messages in a single `submitBatch` call.
const int kMaxSubmitBatchSize = 64;

/// Checkpoint cadence (ledger entries per checkpoint).
const int kCheckpointIntervalEntries = 20;
