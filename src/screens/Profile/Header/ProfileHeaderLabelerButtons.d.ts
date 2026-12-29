import {type ReactElement} from 'react'

import {type useHaptics} from '#/lib/haptics/Haptics'
import {type useLabelerSubscriptionMutation} from '#/state/queries/labeler'
import {type useDialogControl} from '#/components/Dialog'
import {type useAnalytics} from '#/analytics'
import {type LabelerButtonsProps} from './ProfileHeaderLabeler'

export function useLabelerButtonsCore(
  props: LabelerButtonsProps,
  subscribe: (
    profile: LabelerButtonsProps['profile'],
    isSubscribed: boolean,
    haptics: ReturnType<typeof useHaptics>,
    toggleSubscription: ReturnType<
      typeof useLabelerSubscriptionMutation
    >['mutateAsync'],
    ax: ReturnType<typeof useAnalytics>,
    reset: () => void,
    cantSubscribePrompt: ReturnType<typeof useDialogControl>,
  ) => Promise<void>,
): ReactElement
