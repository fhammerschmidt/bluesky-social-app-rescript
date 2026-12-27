import {type PropsWithChildren, useContext} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {InviteInfo} from './components/InviteInfo'
import {FindContactsGoBackContext, type State} from './contactsFlowState'
import {FindContactsBannerNUX} from './FindContactsBannerNUX'
import {FindContactsFlow} from './FindContactsFlow'
const mockChild = jest.fn(
  (_name: string, _props: unknown, _back: unknown) => {},
)
function MockScreen(name: string, props: unknown) {
  const back = useContext(FindContactsGoBackContext)
  mockChild(name, props, back)
  return null
}
jest.mock('./screens/PhoneInput', () => {
  const PhoneInput = (props: unknown) => MockScreen('phone', props)
  return {PhoneInput, make: PhoneInput}
})
jest.mock('./screens/VerifyNumber', () => {
  const VerifyNumber = (props: unknown) => MockScreen('verify', props)
  return {VerifyNumber, make: VerifyNumber}
})
jest.mock('./screens/GetContacts', () => {
  const GetContacts = (props: unknown) => MockScreen('contacts', props)
  return {GetContacts, make: GetContacts}
})
jest.mock('./screens/ViewMatches', () => {
  const ViewMatches = (props: unknown) => MockScreen('matches', props)
  return {ViewMatches, make: ViewMatches}
})
let mockWeb = false
let mockLocation: {countryCode: string} = {countryCode: 'DE'}
let mockNux: {completed: boolean} | undefined
let mockVariables: unknown
let mockAndroid = true
const mockEvents: unknown[] = []
const mockSave = jest.fn((props: unknown) => {
  mockEvents.push(['save', props])
})
const mockMetric = jest.fn((name: string, props: unknown) => {
  mockEvents.push(['metric', name, props])
})
const mockControl = {open: jest.fn(), close: jest.fn()}
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
const mockTheme = {
  atoms: mockAtoms,
  palette: {primary_200: 'first', primary_50: 'second', primary_900: 'text'},
}
const mockGradient = jest.fn((_props: unknown) => {})
const mockImage = jest.fn((_props: unknown) => {})
const mockOutline = jest.fn((_props: unknown) => {})
const mockButtons = jest.fn((_props: unknown) => {})
const mockLink = jest.fn((_props: unknown) => {})
const mockIcons = jest.fn((_props: unknown) => {})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  IS_DEV: false,
}))
jest.mock('#/geolocation/geolocationProvider', () => ({
  useGeolocation: () => mockLocation,
}))
jest.mock('#/state/queries/nuxs/nuxQueries', () => ({
  Nux: {FindContactsDismissibleBanner: 'FindContactsDismissibleBanner'},
  useNux: () => ({nux: mockNux, status: 'ready'}),
  useSaveNux: () => ({mutate: mockSave, variables: mockVariables}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  android: (style: unknown) => (mockAndroid ? style : undefined),
}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: ({
    children,
    ...props
  }: PropsWithChildren<Record<string, unknown>>) => {
    mockGradient(props)
    return <MockView>{children}</MockView>
  },
}))
jest.mock('expo-image', () => ({
  Image: (props: unknown) => {
    mockImage(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: (props: unknown) => {
    mockIcons(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: (props: unknown) => {
    mockIcons(props)
    return null
  },
}))
type PressProps = PropsWithChildren<{
  label: string
  onPress: () => void
  [key: string]: unknown
}>
jest.mock('#/components/Button', () => ({
  Button: ({children, ...props}: PressProps) => {
    mockButtons(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  Link: ({children, ...props}: PressProps) => {
    mockLink(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {children}
      </MockPressable>
    )
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  Outer: ({children, ...props}: PropsWithChildren<Record<string, unknown>>) => {
    mockOutline(props)
    return <MockView>{children}</MockView>
  },
  Handle: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
}))
const states: State[] = [
  {step: '1: phone input'},
  {
    step: '2: verify number',
    phoneCountryCode: 'DE',
    phoneNumber: '123',
    lastSentAt: null,
  },
  {
    step: '3: get contacts',
    phoneCountryCode: 'DE',
    phoneNumber: '123',
    token: 'test-only',
  },
  {step: '4: view matches', contacts: [], matches: [], dismissedMatches: []},
]
describe('contact discovery', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockEvents.length = 0
    mockWeb = false
    mockAndroid = true
    mockLocation = {countryCode: 'DE'}
    mockNux = undefined
    mockVariables = undefined
  })
  test('flow forwards exact refs and only the active step, with the original context', async () => {
    const dispatch = jest.fn(),
      onBack = jest.fn(),
      onCancel = jest.fn()
    for (const [i, state] of states.entries()) {
      mockChild.mockClear()
      const tree = await renderAsync(
        <FindContactsFlow
          state={state}
          dispatch={dispatch}
          onBack={onBack}
          onCancel={onCancel}
          context="Onboarding"
        />,
      )
      expect(mockChild).toHaveBeenCalledTimes(1)
      const [screen, props, back] = mockChild.mock.calls[0]
      expect(screen).toBe(['phone', 'verify', 'contacts', 'matches'][i])
      expect(back).toBe(onBack)
      expect(props).toEqual({
        state,
        dispatch,
        context: 'Onboarding',
        [['onSkip', 'onSkip', 'onCancel', 'onNext'][i]]: onCancel,
      })
      expect((props as {state: State}).state).toBe(state)
      await tree.unmountAsync()
    }
  })
  test('banner guards and exact save-before-metric order, gradient and asset props', async () => {
    const i18n = setupI18n({locale: 'en', messages: {en}})
    const make = () =>
      renderAsync(
        <I18nProvider i18n={i18n}>
          <FindContactsBannerNUX />
        </I18nProvider>,
      )
    for (const suppress of [
      () => {
        mockWeb = true
      },
      () => {
        mockVariables = {}
      },
      () => {
        mockNux = {completed: true}
      },
      () => {
        mockLocation = {countryCode: 'ZZ'}
      },
    ]) {
      mockWeb = false
      mockVariables = undefined
      mockNux = undefined
      mockLocation = {countryCode: 'DE'}
      suppress()
      const tree = await make()
      expect(tree.toJSON()).toBeNull()
      await tree.unmountAsync()
    }
    mockWeb = false
    mockVariables = undefined
    mockNux = {completed: false}
    mockLocation = {countryCode: 'DE'}
    const tree = await make()
    expect(mockGradient).toHaveBeenLastCalledWith(
      expect.objectContaining({
        colors: ['first', 'second'],
        start: {x: 0, y: 0.5},
        end: {x: 1, y: 0.5},
      }),
    )
    expect(mockImage).toHaveBeenLastCalledWith(
      expect.objectContaining({
        accessibilityIgnoresInvertColors: true,
        useAppleWebpCodec: true,
        style: [
          {height: 70, aspectRatio: 573 / 286},
          {atom: 'self_end'},
          {atom: 'mt_sm'},
        ],
      }),
    )
    expect(mockLink).toHaveBeenLastCalledWith(
      expect.objectContaining({to: {screen: 'FindContactsFlow'}}),
    )
    act(() =>
      fireEvent.press(
        tree.getByLabelText('Import contacts to find your friends'),
      ),
    )
    act(() => fireEvent.press(tree.getByLabelText('Dismiss banner')))
    expect(mockEvents).toEqual([
      ['metric', 'contacts:nux:bannerPressed', {}],
      [
        'save',
        {
          id: 'FindContactsDismissibleBanner',
          completed: true,
          data: undefined,
        },
      ],
      ['metric', 'contacts:nux:bannerDismissed', {}],
    ])
    await tree.unmountAsync()
  })
  test('invite dialog preserves callback identity, offset, translation and done close', async () => {
    const i18n = setupI18n({locale: 'en', messages: {en, de}})
    const iconStyle = {color: 'red'}
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <InviteInfo iconStyle={iconStyle} iconOffset={4.5} />
      </I18nProvider>,
    )
    expect(mockButtons.mock.calls[0][0]).toEqual(
      expect.objectContaining({
        onPress: mockControl.open,
        style: {transform: [{translateY: 4.5}]},
      }),
    )
    expect(mockIcons).toHaveBeenLastCalledWith({style: iconStyle, size: 'sm'})
    expect(mockOutline).toHaveBeenLastCalledWith({
      control: mockControl,
      nativeOptions: {preventExpansion: true},
    })
    expect(tree.getByText('• Choose who to invite')).toBeTruthy()
    act(() =>
      fireEvent.press(
        tree.getByLabelText('Learn more about how inviting friends works'),
      ),
    )
    expect(mockControl.open).toHaveBeenCalledTimes(1)
    act(() => fireEvent.press(tree.getByLabelText('Done')))
    expect(mockControl.close).toHaveBeenCalledTimes(1)
    await tree.unmountAsync()
  })
})
