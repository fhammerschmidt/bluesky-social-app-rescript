import type * as bsky from '#/types/bsky'

export function AvatarStack(props: {
  profiles: bsky.profile.AnyProfileView[]
  size?: number
  numPending?: number
  backgroundColor?: string
  borderWidth?: number
  overlap?: number
  lastOnTop?: boolean
}): React.ReactElement
export function AvatarStackWithFetch(props: {
  profiles: string[]
  size?: number
  backgroundColor?: string
}): React.ReactElement | null
