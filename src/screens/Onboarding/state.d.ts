import type {Context as ReactContext, Dispatch} from 'react'

import type {AvatarColor, Emoji} from './StepProfile/OnboardingAvatarTypes'

type OnboardingScreen =
  | 'profile'
  | 'interests'
  | 'suggested-accounts'
  | 'suggested-starterpacks'
  | 'find-contacts-intro'
  | 'find-contacts'
  | 'finished'

export type OnboardingState = {
  screens: Record<OnboardingScreen, boolean>
  activeStep: OnboardingScreen
  stepTransitionDirection: 'Forward' | 'Backward'

  interestsStepResults: {
    selectedInterests: string[]
  }
  profileStepResults: {
    isCreatedAvatar: boolean
    image?: {
      path: string
      mime: string
      size: number
      width: number
      height: number
    }
    imageUri?: string
    imageMime?: string
    creatorState?: {
      emoji: Emoji
      backgroundColor: AvatarColor
    }
  }
}

export type OnboardingAction =
  | {
      type: 'next'
    }
  | {
      type: 'prev'
    }
  | {
      type: 'skip-contacts'
    }
  | {
      type: 'finish'
    }
  | {
      type: 'setInterestsStepResults'
      selectedInterests: string[]
    }
  | {
      type: 'setProfileStepResults'
      isCreatedAvatar: boolean
      image: OnboardingState['profileStepResults']['image'] | undefined
      imageUri: string | undefined
      imageMime: string
      creatorState:
        | {
            emoji: Emoji
            backgroundColor: AvatarColor
          }
        | undefined
    }

export function createInitialOnboardingState(options?: {
  starterPacksStepEnabled: boolean
  findContactsStepEnabled: boolean
}): OnboardingState
export const Context: ReactContext<{
  state: OnboardingState
  dispatch: Dispatch<OnboardingAction>
} | null>
export function reducer(
  state: OnboardingState,
  action: OnboardingAction,
): OnboardingState
export function useOnboardingInternalState(): {
  state: OnboardingState & {
    canGoBack: boolean
    activeStepIndex: number
    totalSteps: number
  }
  dispatch: Dispatch<OnboardingAction>
}
