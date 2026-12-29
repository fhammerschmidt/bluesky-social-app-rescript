import {type ComponentRef, type PropsWithChildren, type RefObject} from 'react'
import {
  Pressable as MockPressable,
  type StyleProp,
  StyleSheet,
  Text as MockText,
  View,
  type ViewStyle,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEventAsync,
  renderAsync,
  renderHookAsync,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as L from '../OnboardingLayout'
import * as State from '../state'

let mockMobile = false
let mockPhone = false
let mockWeb = true
let mockAndroid = false
let mockInternal = false
let mockWindowHeight = 800
const mockInsets = {top: 20, bottom: 10}
const mockAtoms = new Proxy({}, {get: (_t, key) => ({atom: String(key)})})
const mockTheme = {
  atoms: {
    bg: {backgroundColor: 'white'},
    border_contrast_low: {borderColor: 'grey'},
    text_contrast_medium: {color: 'silver'},
  },
}
const mockOnboardDispatch = jest.fn()
const mockScrollTo = jest.fn()
const mockScroll = jest.fn((_props: Record<string, unknown>) => {})
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
let mockY = 700
let mockHeight = 200
const mockVisible = jest.fn()
const mockMeasure = jest.fn(
  (cb: (x: number, y: number, width: number, height: number) => void) =>
    cb(0, mockY, 200, mockHeight),
)
const measuredRef = {
  current: {measureInWindow: mockMeasure},
} as unknown as RefObject<ComponentRef<typeof View> | null>
jest.mock('react-native', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  const ScrollView = React.forwardRef<
    {scrollTo: typeof mockScrollTo},
    PropsWithChildren<{onScroll: () => void}>
  >(function MockScrollView(props, ref) {
    'use no memo'
    React.useImperativeHandle(ref, () => ({scrollTo: mockScrollTo}), [])
    mockScroll(props)
    const viewProps: React.ComponentProps<typeof actual.View> & {
      onScroll: () => void
    } = {testID: 'onboarding-scroll', onScroll: props.onScroll}
    return React.createElement(actual.View, viewProps, props.children)
  })
  return Object.create(actual, {
    View: {value: actual.View, enumerable: true},
    ScrollView: {value: ScrollView, enumerable: true},
    useWindowDimensions: {
      value: () => ({height: mockWindowHeight, width: 400}),
      enumerable: true,
    },
  })
})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  tokens: {space: {lg: 16, md: 12}},
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtPhone: mockPhone, gtMobile: mockMobile}),
  web: (value: unknown) => (mockWeb ? value : undefined),
  native: (value: unknown) => (mockWeb ? undefined : value),
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_ANDROID() {
    return mockAndroid
  },
  get IS_INTERNAL() {
    return mockInternal
  },
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => mockInsets,
}))
jest.mock('#/state/ShellState', () => ({
  useOnboardingDispatch: () => mockOnboardDispatch,
}))
jest.mock('#/components/Layout', () => ({HEADER_SLOT_SIZE: 40}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<{
      label: string
      onPress: () => void
      shape?: string
    }>,
  ) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  P: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))
jest.mock('react-native-svg', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: View,
    Path: () => null,
    Circle: () => null,
    Rect: () => null,
  }
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const dispatch = jest.fn()
let state: State.OnboardingState
const Wrapper = ({children}: PropsWithChildren) => {
  'use no memo'
  return (
    <I18nProvider i18n={i18n}>
      <State.Context.Provider value={{state, dispatch}}>
        <L.OnboardingControls.Provider>
          <L.OnboardingHeaderSlot.Provider>
            {children}
          </L.OnboardingHeaderSlot.Provider>
        </L.OnboardingControls.Provider>
      </State.Context.Provider>
    </I18nProvider>
  )
}
const Probe = () => {
  const check = L.useOnboardingScrollViewVisibility(measuredRef, mockVisible)
  return <MockPressable testID="visibility-check" onPress={check} />
}
const Content = ({showProbe = true}: {showProbe?: boolean}) => (
  <L.Layout>
    <L.OnboardingPosition />
    <L.OnboardingTitleText>Title</L.OnboardingTitleText>
    <L.OnboardingDescriptionText>Body</L.OnboardingDescriptionText>
    <L.OnboardingControls.Portal>
      <MockText>Footer action</MockText>
    </L.OnboardingControls.Portal>
    <L.OnboardingHeaderSlot.Portal>
      <MockText>Header action</MockText>
    </L.OnboardingHeaderSlot.Portal>
    {showProbe && <Probe />}
  </L.Layout>
)
const flatten = (style: unknown) =>
  StyleSheet.flatten(style as StyleProp<ViewStyle>)
beforeEach(() => {
  jest.clearAllMocks()
  mockMobile = false
  mockPhone = false
  mockWeb = true
  mockAndroid = false
  mockInternal = false
  mockWindowHeight = 800
  mockY = 700
  mockHeight = 200
  state = State.createInitialOnboardingState()
  i18n.activate('en')
})

test('real portals, measured viewport 50% threshold, scroll subscription and unsubscribe', async () => {
  const screen = await renderAsync(<Content />, {wrapper: Wrapper})
  expect(screen.getByText('Step 1 of 4')).toBeTruthy()
  expect(screen.getByText('Footer action')).toBeTruthy()
  expect(screen.getByText('Header action')).toBeTruthy()
  expect(screen.getByText('Title')).toBeTruthy()
  expect(screen.getByText('Body')).toBeTruthy()
  expect(mockVisible).toHaveBeenCalledTimes(1)
  const scroll = screen.getByTestId('onboarding-scroll')
  mockVisible.mockClear()
  mockY = 701
  await fireEventAsync(scroll, 'scroll')
  expect(mockVisible).not.toHaveBeenCalled()
  const layouts = screen
    .UNSAFE_getAllByType(View)
    .filter(node => typeof node.props.onLayout === 'function')
  expect(layouts).toHaveLength(2)
  await fireEventAsync(layouts[0], 'layout', {
    nativeEvent: {layout: {height: 100, width: 400}},
  })
  await fireEventAsync(layouts[1], 'layout', {
    nativeEvent: {layout: {height: 200, width: 400}},
  })
  expect(mockScroll.mock.calls.at(-1)?.[0]).toMatchObject({
    contentContainerStyle: {
      borderWidth: 0,
      minHeight: '100%',
      paddingTop: 100,
      paddingBottom: 200,
    },
    scrollEventThrottle: 100,
    scrollIndicatorInsets: {bottom: 190},
    dataSet: {'stable-gutters': 1},
    showsVerticalScrollIndicator: true,
    centerContent: false,
  })
  mockVisible.mockClear()
  mockY = 500
  await fireEventAsync(scroll, 'scroll')
  expect(mockVisible).toHaveBeenCalledTimes(1)
  mockY = 501
  await fireEventAsync.press(screen.getByTestId('visibility-check'))
  expect(mockVisible).toHaveBeenCalledTimes(1)
  mockY = 50
  mockHeight = 100
  await fireEventAsync(scroll, 'scroll')
  expect(mockVisible).toHaveBeenCalledTimes(2)
  mockHeight = 0
  await fireEventAsync(scroll, 'scroll')
  expect(mockVisible).toHaveBeenCalledTimes(2)
  await screen.rerenderAsync(<Content showProbe={false} />)
  const count = mockMeasure.mock.calls.length
  await fireEventAsync(scroll, 'scroll')
  expect(mockMeasure).toHaveBeenCalledTimes(count)
})

test('active-step scroll reset, native/web and mobile header/footer controls, locale', async () => {
  const screen = await renderAsync(<Content />, {wrapper: Wrapper})
  expect(mockScrollTo).not.toHaveBeenCalled()
  expect(screen.queryByLabelText('Go back to previous step')).toBeNull()
  state = {...state, activeStep: 'interests'}
  await screen.rerenderAsync(<Content />)
  expect(mockScrollTo).toHaveBeenCalledTimes(1)
  expect(mockScrollTo).toHaveBeenLastCalledWith({y: 0, animated: false})
  expect(screen.getByText('Step 2 of 4')).toBeTruthy()
  expect(mockButton.mock.calls.at(-1)?.[0].shape).toBe('round')
  await fireEventAsync.press(screen.getByLabelText('Go back to previous step'))
  expect(dispatch).toHaveBeenLastCalledWith({type: 'prev'})
  state = {...state, interestsStepResults: {selectedInterests: ['music']}}
  await screen.rerenderAsync(<Content />)
  expect(mockScrollTo).toHaveBeenCalledTimes(1)
  await screen.unmountAsync()
  mockMobile = true
  mockWeb = false
  mockAndroid = true
  mockInternal = true
  const mobileScreen = await renderAsync(<Content />, {wrapper: Wrapper})
  expect(mobileScreen.queryByText('Header action')).toBeNull()
  expect(mobileScreen.getByText('Footer action')).toBeTruthy()
  expect(mockScroll.mock.calls.at(-1)?.[0]).toMatchObject({
    centerContent: true,
    showsVerticalScrollIndicator: false,
    contentContainerStyle: {paddingTop: 40},
  })
  expect(mockButton.mock.calls.at(-1)?.[0].shape).toBe('square')
  await fireEventAsync.press(
    mobileScreen.getByLabelText('Clear onboarding state'),
  )
  expect(mockOnboardDispatch).toHaveBeenLastCalledWith({type: 'skip'})
  expect(
    mobileScreen
      .UNSAFE_getAllByType(View)
      .some(node => flatten(node.props.style)?.paddingBottom === 22),
  ).toBe(true)
  act(() => {
    i18n.activate('de')
  })
  expect(mobileScreen.getByText('Schritt 2 von 4')).toBeTruthy()
})

test('visibility hook rejects use without the layout provider', async () => {
  await expect(
    renderHookAsync(() =>
      L.useOnboardingScrollViewVisibility(measuredRef, mockVisible),
    ),
  ).rejects.toThrow(
    'useOnboardingScrollViewVisibility must be used within Onboarding Layout',
  )
})
