/**
 * Contract the Missiora app expects from the Dispatcher AI backend.
 *
 * STATUS: PROPOSAL. No backend contract was available when the app was written.
 * The app (lib/core/network/rest_dispatcher_api.dart) and the mock server
 * (lib/mock/mock_http_server.dart) both follow this file. Adapt the REST client
 * if the real API differs; nothing else in the app knows the wire format.
 *
 * All dates are ISO 8601 in UTC. Every route except the first two needs
 * `Authorization: Bearer <accessToken>`.
 */

export type Language = 'en' | 'fr' | 'ar';
export type LocalizedText = Partial<Record<Language, string>>;
export type WorkerRole = 'driver' | 'picker' | 'hotel';
export type MissionStatus =
  | 'assigned' | 'accepted' | 'inProgress' | 'issue'
  | 'completed' | 'cancelled'
  /** Sent to the previous worker when the mission moves to someone else. */
  | 'reassigned';
export type MissionPriority = 'low' | 'normal' | 'high' | 'urgent';

export interface Worker { id: string; name: string; role: WorkerRole; site: string }

export interface ScanTarget {
  id: string;
  label: LocalizedText;
  /** hex(sha256(missionId + ':' + code.trim().toUpperCase())) */
  codeHash: string;
  location?: string;
  quantity: number;
}

export interface Mission {
  id: string;
  code: string;
  /** Grows by at least one at every change. The app ignores older versions. */
  version: number;
  role: WorkerRole;
  status: MissionStatus;
  priority: MissionPriority;
  title: LocalizedText;
  place: LocalizedText;
  address: LocalizedText;
  instructions: LocalizedText;
  windowStart: string;
  windowEnd: string;
  latitude: number | null;
  longitude: number | null;
  contactName: string | null;
  contactPhone: string | null;
  targets: ScanTarget[];
  scannedIds: string[];
  proofRequired: boolean;
  proofId: string | null;
  issueReason: IssueReason | null;
  issueNote: string | null;
}

export type IssueReason =
  | 'nobodyThere' | 'wrongAddress' | 'damaged' | 'missingItem' | 'noAccess' | 'other';

/** POST /v1/auth/token  -> 200 SignInResponse | 401 */
export interface SignInRequest { username: string; password: string }
export interface Tokens { accessToken: string; refreshToken: string; expiresAt: string }
export type SignInResponse = Tokens & { worker: Worker };

/** POST /v1/auth/refresh -> 200 Tokens | 401. The old refresh token stops working. */
export interface RefreshRequest { refreshToken: string }

/** POST /v1/auth/sign-out -> 204 */

/** GET /v1/missions/changes?cursor=… -> 200 */
export interface MissionChanges {
  cursor: string;
  /** True when the cursor was missing or unknown: `missions` is then complete. */
  reset: boolean;
  missions: Mission[];
}

/**
 * POST /v1/missions/:id/actions
 * Header `Idempotency-Key` equals `id`. A key that was already applied must
 * return 200 with the current mission and change nothing.
 *
 *   200 { mission: Mission }
 *   409 ConflictBody         the dispatcher's changes contradict the action
 *   422 { code: string }     the action can never be applied
 *   429 / 503                try later, `Retry-After` in seconds is honoured
 *
 * `baseVersion` differing from the current version is not a conflict by itself:
 * a new priority does not stop a worker from starting. With `override: true`
 * the worker has seen the conflict and insists; the server accepts when the
 * last answer said `canOverride`.
 */
export interface MissionAction {
  id: string;
  type: 'accept' | 'start' | 'scan' | 'reportIssue' | 'proof' | 'complete';
  baseVersion: number;
  occurredAt: string;
  override: boolean;
  payload:
    | Record<string, never>
    | { targetId: string }
    | { reason: IssueReason; note?: string }
    | { proofId: string };
}
export interface ConflictBody { code: 'mission_changed'; canOverride: boolean; mission: Mission }

/**
 * PUT /v1/missions/:id/proofs/:proofId   multipart/form-data
 * Same answers and same idempotency rule as actions.
 *
 *   action     JSON of a MissionAction with type 'proof'
 *   metadata   JSON of ProofMetadata
 *   photo      image/jpeg
 *   signature  image/png
 */
export interface ProofMetadata {
  id: string;
  signedBy: string;
  capturedAt: string;
  latitude: number | null;
  longitude: number | null;
  accuracy: number | null;
}

/** POST /v1/tracking -> 204. Points already known by `id` are ignored. */
export interface TrackBatch {
  points: {
    id: string; missionId: string;
    latitude: number; longitude: number; accuracy: number; recordedAt: string;
  }[];
}

/** PUT /v1/devices/:deviceId -> 204 */
export interface DeviceRegistration { pushToken: string; platform: 'android' | 'ios'; locale: Language }

/**
 * WS /v1/realtime
 * The first client message authenticates; tokens never appear in the URL.
 * Close code 4401 means the token was refused.
 */
export type ClientMessage = { type: 'auth'; token: string };
export type ServerMessage =
  | { type: 'ready' }
  | { type: 'mission.changed'; eventId: string; mission: Mission };

/**
 * Firebase Cloud Messaging, data-only message. `title` and `body` are written
 * in the locale registered for the device.
 */
export interface PushData { type: 'mission.changed'; missionId: string; title: string; body: string }
