import type * as bsky from '#/types/bsky'

export type FullVerificationState = {
  profile: {
    role: 'default' | 'verifier'
    isVerified: boolean
    wasVerified: boolean
    isViewer: boolean
    showBadge: boolean
  }
  viewer:
    | {role: 'default'; isVerified: boolean}
    | {role: 'verifier'; isVerified: boolean; hasIssuedVerification: boolean}
}
export type SimpleVerificationState = {
  role: 'default' | 'verifier'
  isVerified: boolean
  showBadge: boolean
}
export function useFullVerificationState(props: {
  profile: bsky.profile.AnyProfileView
}): FullVerificationState
export function useSimpleVerificationState(props: {
  profile?: bsky.profile.AnyProfileView
}): SimpleVerificationState
