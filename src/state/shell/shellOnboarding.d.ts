import {type ComponentType, type PropsWithChildren} from 'react'

import {type Schema} from '#/state/persisted/PersistedStore'
export const OnboardingScreenSteps: {
  readonly Welcome: 'Welcome'
  readonly RecommendedFeeds: 'RecommendedFeeds'
  readonly RecommendedFollows: 'RecommendedFollows'
  readonly Home: 'Home'
}
type OnboardingStep =
  (typeof OnboardingScreenSteps)[keyof typeof OnboardingScreenSteps]
type Action =
  | {type: 'set'; step: OnboardingStep}
  | {type: 'next'; currentStep?: OnboardingStep}
  | {type: 'start'}
  | {type: 'finish'}
  | {type: 'skip'}
export type StateContext = Schema['onboarding'] & {
  isActive: boolean
  isComplete: boolean
}
export type DispatchContext = (action: Action) => void
export const Provider: ComponentType<PropsWithChildren<{}>>
export function useOnboardingState(): StateContext
export function useOnboardingDispatch(): DispatchContext
export function isOnboardingActive(): boolean
