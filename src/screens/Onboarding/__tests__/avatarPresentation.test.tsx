import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {AvatarPresentation} from '../StepProfile/AvatarPresentation'
import {avatarColors, emojiItems} from '../StepProfile/OnboardingAvatarTypes'
import {
  AvatarContext,
  type AvatarContextValue,
  useAvatar,
} from '../StepProfile/onboardingAvatarUi'

type Props = Parameters<typeof AvatarPresentation>[0]
const mockTrace: unknown[] = []
const mockPromise = Promise.resolve()
const mockOpen = () => {
  mockTrace.push(['open'])
}
const mockLibrary = () => {
  mockTrace.push(['library'])
  return mockPromise
}
const mockContinue = () => {
  mockTrace.push(['continue'])
  return mockPromise
}
const mockSecondary = () => {
  mockTrace.push(['secondary'])
}
const mockDone = () => {
  mockTrace.push(['done'])
}
const mockClose = () => {
  mockTrace.push(['close'])
}
const mockControl: Props['creatorControl'] = {
  id: 'synthetic-avatar',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
let mockValue: AvatarContextValue
let mockOpenLibrary: () => unknown
let mockOpenCreator: () => unknown
let mockContinueHandler: () => unknown
let mockContextIdentity = false
const mockCanvasCapture = () => Promise.resolve('synthetic://canvas')
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: '#eee'},
    border_contrast_low: {borderColor: '#ddd'},
  },
} as Props['theme']
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
}))
jest.mock('#/screens/Onboarding/OnboardingLayout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    OnboardingControls: {Portal: View},
    OnboardingPosition: View,
    OnboardingTitleText: Text,
    OnboardingDescriptionText: Text,
  }
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    CircleInfo_Stroke2_Corner0_Rounded: (props: object) =>
      R.createElement(View, {...props, testID: 'error-icon'}),
  }
})
jest.mock('#/components/Dialog', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: ({
      children,
      control,
      nativeOptions,
    }: {
      children: ReactNode
      control: unknown
      nativeOptions: unknown
    }) =>
      R.createElement(
        View,
        {testID: 'dialog', ...{control, nativeOptions}},
        children,
      ),
    Handle: View,
    ScrollableInner: View,
  }
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text, Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    Button: ({
      label,
      children,
      onPress,
      testID,
      ...props
    }: {
      label: string
      children: ReactNode
      onPress: () => unknown
      testID?: string
    }) => {
      if (testID === 'onboardingContinue') mockContinueHandler = onPress
      return R.createElement(
        Pressable,
        {
          ...props,
          accessibilityLabel: label,
          onPress,
          testID: testID ?? 'done',
        },
        children,
      )
    },
  }
})
jest.mock('../StepProfile/AvatarCircle', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const actual = jest.requireActual<
    typeof import('../StepProfile/onboardingAvatarUi')
  >('../StepProfile/onboardingAvatarUi')
  const AvatarCircle = ({
    openLibrary,
    openCreator,
  }: {
    openLibrary: () => unknown
    openCreator: () => unknown
  }) => {
    mockContextIdentity = actual.useAvatar() === mockValue
    mockOpenLibrary = openLibrary
    mockOpenCreator = openCreator
    return R.createElement(View, {testID: 'avatar-circle'})
  }
  return {AvatarCircle, make: AvatarCircle}
})
jest.mock('../StepProfile/AvatarCreatorCircle', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const AvatarCreatorCircle = (props: object) =>
    R.createElement(View, {...props, testID: 'creator-circle'})
  return {AvatarCreatorCircle, make: AvatarCreatorCircle}
})
jest.mock('../StepProfile/AvatarCreatorItems', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const AvatarCreatorItems = ({
    type,
    avatar,
    setAvatar,
  }: {
    type: string
    avatar: AvatarContextValue['avatar']
    setAvatar: AvatarContextValue['setAvatar']
  }) =>
    R.createElement(Pressable, {
      testID: type,
      onPress: () => setAvatar(prev => ({...prev, useCreatedAvatar: true})),
      ...{avatar},
    })
  return {AvatarCreatorItems, make: AvatarCreatorItems}
})
jest.mock('../StepProfile/PlaceholderCanvas', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const PlaceholderCanvas = R.forwardRef(
    function MockPlaceholderCanvas(_props, ref) {
      R.useImperativeHandle(ref, () => ({capture: mockCanvasCapture}))
      return null
    },
  )
  return {PlaceholderCanvas, make: PlaceholderCanvas}
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return 'function'
  if (Array.isArray(value)) return value.map(normalize)
  if (value !== null && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
function capture(
  locale: (typeof locales)[number],
  wide: boolean,
  created: boolean,
  error: string,
) {
  mockTrace.length = 0
  const avatar = {
    placeholder: emojiItems.at,
    backgroundColor: avatarColors[0],
    useCreatedAvatar: created,
    image: undefined,
  }
  mockValue = {
    avatar,
    setAvatar: change => {
      mockTrace.push([
        'set-avatar',
        typeof change === 'function' ? change(avatar) : change,
      ])
    },
  }
  const canvasRef: Props['canvasRef'] = {current: null}
  const r = render(
    createElement(
      I18nProvider,
      {i18n: locale},
      createElement(AvatarPresentation, {
        value: mockValue,
        theme: mockTheme,
        gtMobile: wide,
        error,
        onContinue: mockContinue,
        openLibrary: mockLibrary,
        creatorControl: mockControl,
        onSecondaryPress: mockSecondary,
        onDoneCreating: mockDone,
        canvasRef,
      }),
    ),
  )
  const snapshot = normalize(r.toJSON())
  const contextIdentity = mockContextIdentity
  const callbackIdentity =
    mockOpenLibrary === mockLibrary &&
    mockOpenCreator === mockOpen &&
    mockContinueHandler === mockContinue
  const canvasIdentity = canvasRef.current?.capture === mockCanvasCapture
  act(() => {
    mockOpenLibrary()
    mockOpenCreator()
    mockContinueHandler()
  })
  fireEvent.press(r.getByTestId('onboardingAvatarCreator'))
  fireEvent.press(r.getByTestId('emojis'))
  fireEvent.press(r.getByTestId('colors'))
  fireEvent.press(r.getByTestId('done'))
  r.unmount()
  return {
    snapshot,
    events: normalize(mockTrace),
    contextIdentity,
    callbackIdentity,
    canvasIdentity,
  }
}
test.each([
  [false, false, ''],
  [false, true, 'Synthetic error'],
  [true, false, 'Synthetic error'],
  [true, true, ''],
] as const)(
  'avatar presentation preserves raw context, callbacks, ref and controls %s %s %s',
  (wide, created, error) => {
    const result = capture(locales[0], wide, created, error)
    expect(result.contextIdentity).toBe(true)
    expect(result.callbackIdentity).toBe(true)
    expect(result.canvasIdentity).toBe(true)
    const snapshot = JSON.stringify(result.snapshot)
    expect(snapshot).toContain(
      created ? 'Upload a photo instead' : 'Create an avatar instead',
    )
    expect(snapshot).toContain('Give your profile a face')
    expect(snapshot).toContain('onboardingContinue')
    expect(snapshot).toContain('onboardingAvatarCreator')
    expect(snapshot).toContain('preventExpansion')
    if (error) expect(snapshot).toContain(error)
    else expect(snapshot).not.toContain('error-icon')
    expect(result.events).toEqual([
      ['library'],
      ['open'],
      ['continue'],
      ['secondary'],
      ['set-avatar', normalize({...mockValue.avatar, useCreatedAvatar: true})],
      ['set-avatar', normalize({...mockValue.avatar, useCreatedAvatar: true})],
      ['done'],
    ])
  },
)
test('actual context default is empty and the named context is preserved', () => {
  let actual: unknown
  function Outside() {
    actual = useAvatar()
    return null
  }
  const r = render(createElement(Outside))
  expect(actual).toEqual({})
  expect(AvatarContext.displayName).toBe('AvatarContext')
  r.unmount()
})
