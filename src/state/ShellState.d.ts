import {type ComponentType, type PropsWithChildren} from 'react'
export {useSetThemePrefs, useThemePrefs} from './shell/colorMode'
export {useIsDrawerOpen, useSetDrawerOpen} from './shell/drawerOpen'
export {
  useIsDrawerSwipeDisabled,
  useSetDrawerSwipeDisabled,
} from './shell/drawerSwipeDisabled'
export {
  useEnableMinimalShellMode,
  useEnableMinimalShellModeForScreen,
} from './shell/minimalMode'
export {
  useOnboardingDispatch,
  useOnboardingState,
} from './shell/shellOnboarding'
export {useTickEveryMinute} from './shell/tickEveryMinute'
export const Provider: ComponentType<PropsWithChildren<{}>>
