import {type SessionAccount} from '#/state/session'
import {
  type MergeableMetadata,
  type SessionMetadata,
} from '#/analytics/metadata'

export function useMeta(
  metadata?: MergeableMetadata,
): MergeableMetadata | undefined
export function accountToSessionMetadata(
  account: SessionAccount | undefined,
): SessionMetadata | undefined
