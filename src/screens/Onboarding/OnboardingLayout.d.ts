import type {View} from 'react-native'
import type {ComponentRef, PropsWithChildren, ReactNode, RefObject} from 'react'

import type {createPortalGroup} from '#/components/Portal'
import type {TextStyleProp} from '#/alf'
export const OnboardingControls: ReturnType<typeof createPortalGroup>
export const OnboardingHeaderSlot: ReturnType<typeof createPortalGroup>
export function useOnboardingScrollViewVisibility(
  ref: RefObject<ComponentRef<typeof View> | null>,
  onVisible: () => void,
): () => void
export function Layout(props: PropsWithChildren<{}>): ReactNode
export function OnboardingPosition(): ReactNode
export function OnboardingTitleText(
  props: PropsWithChildren<TextStyleProp>,
): ReactNode
export function OnboardingDescriptionText(
  props: PropsWithChildren<TextStyleProp>,
): ReactNode
