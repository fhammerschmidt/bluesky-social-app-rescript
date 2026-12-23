import {type LayoutChangeEvent} from 'react-native'
import type Animated from 'react-native-reanimated'
import {
  type AnimatedRef,
  type useAnimatedScrollHandler,
} from 'react-native-reanimated'

import {type PostDraft} from './state/composer'

export type CancelRef = {onPressCancel: () => void}
export function useComposerCancelRef(): React.RefObject<CancelRef | null>
export function useScrollTracker(options: {
  scrollViewRef: AnimatedRef<Animated.ScrollView>
  stickyBottom: boolean
}): {
  scrollHandler: ReturnType<typeof useAnimatedScrollHandler>
  onScrollViewContentSizeChange: (width: number, height: number) => void
  onScrollViewLayout: (event: LayoutChangeEvent) => void
  topBarAnimatedStyle: {borderBottomWidth: number; borderColor: string}
  bottomBarAnimatedStyle: {borderTopWidth: number; borderColor: string}
}
export function useKeyboardVerticalOffset(): number
export function isEmptyPost(post: PostDraft): boolean
export function useHideKeyboardOnBackground(): void
export function useComposerScrollNavigation(
  composerState: import('./state/composer').ComposerState,
  textInputRef: React.RefObject<
    import('./text-input/TextInput.types').TextInputRef | null
  >,
  stickyBottom: boolean,
): {
  scrollViewRef: AnimatedRef<Animated.ScrollView>
  scrollIntoView: (
    target: React.ComponentRef<typeof import('react-native').View>,
  ) => void
  scrollTracker: ReturnType<typeof useScrollTracker>
  keyboardVerticalOffset: number
}
