import {type ModerationUI} from '@bsky/sdk/moderation'

import {type Link} from '#/components/Link'
export function PreviewContent(props: {
  testID: string
  title: string
  leading?: React.ReactNode
  children?: React.ReactNode
  metadataText?: string[]
  loading?: boolean
  moderation?: ModerationUI
  to?: React.ComponentProps<typeof Link>['to']
  openLabel?: string
  openTestID?: string
}): React.ReactElement
export const make: typeof PreviewContent
