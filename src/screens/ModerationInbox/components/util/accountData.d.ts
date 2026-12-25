export type AccountPreview = {handle?: string; profile?: unknown}
export type AccountEnforcement = {
  state: 'none' | 'suspended' | 'takendown'
  expiresAt?: string
}
export function getHasActiveStrikes(data: unknown): boolean | undefined
export function getAccountPreview(data: unknown): AccountPreview | undefined
export function getAccountEnforcement(
  data: unknown,
): AccountEnforcement | undefined
