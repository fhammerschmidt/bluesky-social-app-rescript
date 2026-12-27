type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) =>
  <ShellLayout>
    <DrawerOpen>
      <DrawerSwipeDisabled>
        <MinimalMode>
          <ColorMode>
            <TickEveryMinute>{children->Option.getOr(React.null)}</TickEveryMinute>
          </ColorMode>
        </MinimalMode>
      </DrawerSwipeDisabled>
    </DrawerOpen>
  </ShellLayout>

let \"Provider" = make
let useSetThemePrefs = ColorMode.useSetThemePrefs
let useThemePrefs = ColorMode.useThemePrefs
let useIsDrawerOpen = DrawerOpen.useIsDrawerOpen
let useSetDrawerOpen = DrawerOpen.useSetDrawerOpen
let useIsDrawerSwipeDisabled = DrawerSwipeDisabled.useIsDrawerSwipeDisabled
let useSetDrawerSwipeDisabled = DrawerSwipeDisabled.useSetDrawerSwipeDisabled
let useEnableMinimalShellMode = MinimalMode.useEnableMinimalShellMode
let useEnableMinimalShellModeForScreen = MinimalMode.useEnableMinimalShellModeForScreen
let useOnboardingDispatch = ShellOnboarding.useOnboardingDispatch
let useOnboardingState = ShellOnboarding.useOnboardingState
let useTickEveryMinute = TickEveryMinute.useTickEveryMinute
