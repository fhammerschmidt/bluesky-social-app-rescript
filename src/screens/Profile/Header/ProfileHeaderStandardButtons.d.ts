import {type ReactElement} from 'react'
import {type ModerationDecision} from '@bsky/sdk/moderation'
import {type useLingui} from '@lingui/react'

import {type HeaderStandardButtonsProps} from './ProfileHeaderStandard'

type Toggle = (
  queue: () => Promise<unknown>,
  displayNameOrHandle: string,
  moderation: ModerationDecision,
  onSuccess: (() => void) | undefined,
  translate: ReturnType<typeof useLingui>['_'],
) => Promise<void>

export function useHeaderStandardButtonsCore(
  props: HeaderStandardButtonsProps,
  actions: {
    follow: Toggle
    unfollow: Toggle
    unblock: (
      queue: () => Promise<unknown>,
      translate: ReturnType<typeof useLingui>['_'],
    ) => Promise<void>
  },
): ReactElement
