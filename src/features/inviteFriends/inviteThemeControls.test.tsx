import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  type PressableProps,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  fireEventAsync,
  renderAsync,
  renderHook,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ActionButtons} from './components/ActionButtons'
import {FollowersPromoBanner} from './components/FollowersPromoBanner'
import {ThemePicker} from './components/ThemePicker'
import {useFollowersPromoDismissed} from './hooks/useFollowersPromoDismissed'
import {useInviteThemeKey} from './hooks/useInviteThemeKey'
import * as themes from './themes'
let mockStored: unknown, mockDismissed: unknown
const mockDevice = {kind: 'device'}
const mockSetTheme = jest.fn(),
  mockSetDismissed = jest.fn()
const mockStorage = jest.fn((_store: unknown, _key: string[]) => {})
const mockEvents: unknown[] = []
const mockMetric = jest.fn((name: string, props: unknown) =>
  mockEvents.push([name, props]),
)
const mockTheme = {
  palette: {
    contrast_50: 'pill',
    contrast_700: 'text',
    contrast_500: 'dismiss',
    primary_50: 'promo',
    primary_700: 'promotext',
  },
}
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
const mockTriggerPress = jest.fn(),
  mockTriggerLong = jest.fn()
const mockTriggerProps = {
  testID: 'theme-trigger',
  accessibilityRole: 'button',
  accessibilityLabel: 'mock theme trigger',
  accessibilityHint: '',
  onPress: mockTriggerPress,
  onLongPress: mockTriggerLong,
  disabled: false,
}
const mockTrigger = jest.fn((_props: unknown) => {})
const mockItem = jest.fn((_props: unknown) => {})
const mockRadio = jest.fn((_props: unknown) => {})
const mockGradient = jest.fn((_props: unknown) => {})
const mockImage = jest.fn((_props: unknown) => {})
const mockStacked = jest.fn((_props: unknown) => {})
const mockPresses = jest.fn((_props: PressableProps) => {})
function MockPress(props: PressableProps) {
  mockPresses(props)
  const NativePressable =
    jest.requireActual<typeof import('react-native')>('react-native').Pressable
  return <NativePressable {...props} />
}
jest.mock('react-native', () =>
  Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(jest.requireActual('react-native')),
      Pressable: {value: MockPress, enumerable: true},
    },
  ),
)
jest.mock('#/storage', () => ({
  get device() {
    return mockDevice
  },
  useStorage: (store: unknown, key: string[]) => {
    mockStorage(store, key)
    return key[0] === 'inviteFriendsThemeKey'
      ? [mockStored, mockSetTheme]
      : [mockDismissed, mockSetDismissed]
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: (props: unknown) => {
    mockGradient(props)
    return null
  },
}))
jest.mock('expo-image', () => ({
  Image: (props: unknown) => {
    mockImage(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronBottom_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconArrowShareRight', () => ({
  ArrowShareRight_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCamera', () => ({
  Camera_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconDownload', () => ({
  Download_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Menu', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Trigger: ({
    children,
    ...props
  }: {
    label: string
    hint: string
    children: (trigger: {props: typeof mockTriggerProps}) => React.ReactNode
  }) => {
    mockTrigger(props)
    return <MockView>{children({props: mockTriggerProps})}</MockView>
  },
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Group: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Item: ({
    children,
    ...props
  }: PropsWithChildren<{label: string; onPress: () => void}>) => {
    mockItem(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {children}
      </MockPressable>
    )
  },
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  ItemRadio: (props: unknown) => {
    mockRadio(props)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  StackedButton: ({
    children,
    ...props
  }: PropsWithChildren<{label: string; onPress: () => void}>) => {
    mockStacked(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        <MockText>{children}</MockText>
      </MockPressable>
    )
  },
}))
jest.mock('../../../assets/images/invite_friends_promo_banner.webp', () => 110)
const keys: themes.InviteThemeKey[] = [
  'dawn',
  'sunlight',
  'day',
  'dusk',
  'twilight',
  'night',
]
describe('invite theme controls', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockEvents.length = 0
    mockStored = undefined
    mockDismissed = undefined
  })
  test('theme table exactly matches original values, object order and distinct variant identity; raw nullish/unknown lookup', () => {
    expect(themes.INVITE_THEME_KEYS).toEqual(keys)
    expect(Object.keys(themes.INVITE_THEMES)).toEqual(keys)
    const originalColors = [
      ['dawn', '#ff6dbe', '#a8ccff', '#ff6dbe', '#ff6dbe'],
      ['sunlight', '#ff8159', '#ffc785', '#ff8159', '#ff8159'],
      ['day', '#006aff', '#006aff', '#75afff', '#006aff'],
      ['dusk', '#f88f47', '#f88f47', '#b15aa2', '#f88f47'],
      ['twilight', '#8b60f7', '#8ec1ff', '#8b60f7', '#8b60f7'],
      ['night', '#0048ad', '#0048ad', '#001533', '#001533'],
    ]
    expect(
      keys.map(key => {
        const t = themes.INVITE_THEMES[key]
        return [
          key,
          t.swatch,
          t.light.gradientFrom,
          t.light.gradientTo,
          t.light.shadowColor,
        ]
      }),
    ).toEqual(originalColors)
    for (const key of keys) {
      const value = themes.INVITE_THEMES[key]
      expect(themes.getInviteTheme(key)).toBe(value)
      expect(value.light).toEqual(value.dark)
      expect(value.light).not.toBe(value.dark)
    }
    expect(themes.getInviteTheme('missing' as themes.InviteThemeKey)).toBe(
      themes.INVITE_THEMES.day,
    )
    // Preserve the original native object lookup even for an inherited property.
    expect(themes.getInviteTheme('toString' as themes.InviteThemeKey)).toBe(
      Object.prototype.toString,
    )
    const old = themes.INVITE_THEMES.dawn
    Object.defineProperty(themes.INVITE_THEMES, 'dawn', {
      value: null,
      writable: true,
      configurable: true,
      enumerable: true,
    })
    expect(themes.getInviteTheme('dawn')).toBe(themes.INVITE_THEMES.day)
    Object.defineProperty(themes.INVITE_THEMES, 'dawn', {
      value: old,
      writable: true,
      configurable: true,
      enumerable: true,
    })
  })
  test('storage key scopes, default and legacy raw stored values, exact setter references', () => {
    for (const [stored, expected] of [
      [undefined, 'day'],
      [null, 'day'],
      ['', 'day'],
      ['dawn', 'dawn'],
      ['missing', 'day'],
      ['toString', 'toString'],
    ]) {
      mockStored = stored
      const hook = renderHook(useInviteThemeKey)
      expect(hook.result.current).toEqual([expected, mockSetTheme])
      expect(hook.result.current[1]).toBe(mockSetTheme)
      expect(mockStorage).toHaveBeenLastCalledWith(mockDevice, [
        'inviteFriendsThemeKey',
      ])
      hook.unmount()
    }
    for (const [stored, expected] of [
      [undefined, false],
      [false, false],
      [true, true],
      [null, null],
    ]) {
      mockDismissed = stored
      const hook = renderHook(useFollowersPromoDismissed)
      expect(hook.result.current).toEqual([expected, mockSetDismissed])
      expect(hook.result.current[1]).toBe(mockSetDismissed)
      expect(mockStorage).toHaveBeenLastCalledWith(mockDevice, [
        'inviteFriendsFollowersPromoDismissed',
      ])
      hook.unmount()
    }
  })
  test('theme-picker original menu labels/order, exact trigger spread/callback and pressed style; chosen theme radio and selection', async () => {
    const i18n = setupI18n({locale: 'en', messages: {en, de}})
    const change = jest.fn()
    const make = (value: themes.InviteThemeKey) => (
      <I18nProvider i18n={i18n}>
        <ThemePicker value={value} onChange={change} />
      </I18nProvider>
    )
    const tree = await renderAsync(make('twilight'))
    expect(mockTrigger).toHaveBeenLastCalledWith({
      label: 'Pick a color theme',
      hint: 'Opens a list of color themes for the QR card',
    })
    expect(
      mockItem.mock.calls.map(call => (call[0] as {label: string}).label),
    ).toEqual(['Dawn', 'Sunlight', 'Day', 'Dusk', 'Twilight', 'Night'])
    expect(mockRadio.mock.calls.map(call => call[0])).toEqual(
      keys.map(key => ({selected: key === 'twilight'})),
    )
    expect(mockGradient.mock.calls[0][0]).toEqual({
      colors: ['#8ec1ff', '#8b60f7'],
      start: {x: 0.5, y: 0},
      end: {x: 0.5, y: 1},
      style: {width: 14, height: 14, borderRadius: 7},
    })
    const trigger = mockPresses.mock.calls
      .map(call => call[0])
      .find(props => props.testID === 'theme-trigger')!
    expect(trigger.onPress).toBe(mockTriggerPress)
    expect(trigger.onLongPress).toBe(mockTriggerLong)
    expect(trigger.disabled).toBe(false)
    expect(
      (trigger.style as (state: {pressed: boolean}) => unknown)({
        pressed: true,
      }),
    ).toEqual(
      expect.objectContaining({
        opacity: 0.7,
        backgroundColor: 'pill',
        paddingLeft: 12,
      }),
    )
    expect(
      (trigger.style as (state: {pressed: boolean}) => unknown)({
        pressed: false,
      }),
    ).toEqual(expect.objectContaining({opacity: 1}))
    await fireEventAsync.press(tree.getByTestId('theme-trigger'))
    expect(mockTriggerPress).toHaveBeenCalledTimes(1)
    await fireEventAsync.press(tree.getByLabelText('Night'))
    expect(change).toHaveBeenLastCalledWith('night')
    await tree.rerenderAsync(make('night'))
    expect(mockRadio.mock.calls.at(-1)![0]).toEqual({selected: true})
    await tree.unmountAsync()
  })
  test('action buttons forward original callbacks and button labels', async () => {
    const onShare = jest.fn(),
      onDownload = jest.fn(),
      onScan = jest.fn(),
      i18n = setupI18n({locale: 'en', messages: {en}})
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <ActionButtons
          onShare={onShare}
          onDownload={onDownload}
          onScan={onScan}
        />
      </I18nProvider>,
    )
    expect(
      mockStacked.mock.calls.map(
        call => (call[0] as {onPress: () => void}).onPress,
      ),
    ).toEqual([onShare, onDownload, onScan])
    await fireEventAsync.press(tree.getByLabelText('Share invite link'))
    await fireEventAsync.press(tree.getByLabelText('Download invite QR code'))
    await fireEventAsync.press(tree.getByLabelText('Open QR code scanner'))
    expect(onShare).toHaveBeenCalledTimes(1)
    expect(onDownload).toHaveBeenCalledTimes(1)
    expect(onScan).toHaveBeenCalledTimes(1)
    await tree.unmountAsync()
  })
  test('promo impression once per mount, sibling pressables, exact pressed state, metric-before-callback order', async () => {
    const onPress = jest.fn(() => mockEvents.push('press')),
      onDismiss = jest.fn(() => mockEvents.push('dismiss')),
      i18n = setupI18n({locale: 'en', messages: {en}})
    const make = () => (
      <I18nProvider i18n={i18n}>
        <FollowersPromoBanner onPress={onPress} onDismiss={onDismiss} />
      </I18nProvider>
    )
    const tree = await renderAsync(make())
    expect(mockEvents).toEqual([['invite:followersPromo:seen', {}]])
    expect(mockImage).toHaveBeenLastCalledWith({
      accessibilityIgnoresInvertColors: true,
      source: 110,
      style: {width: 126, height: 64, marginRight: 16},
      contentFit: 'contain',
    })
    const pressables = mockPresses.mock.calls.map(call => call[0])
    expect(pressables).toHaveLength(2)
    expect(tree.toJSON()).toEqual(
      expect.objectContaining({
        children: [
          expect.objectContaining({
            children: [
              expect.objectContaining({
                props: expect.objectContaining({
                  accessibilityLabel: 'Find and invite friends',
                }),
              }),
              expect.objectContaining({
                props: expect.objectContaining({accessibilityLabel: 'Dismiss'}),
              }),
            ],
          }),
        ],
      }),
    )
    expect(
      (pressables[0].style as (state: {pressed: boolean}) => unknown[])({
        pressed: true,
      }).at(-1),
    ).toEqual(
      expect.objectContaining({opacity: 0.85, backgroundColor: 'promo'}),
    )
    expect(
      (pressables[1].style as (state: {pressed: boolean}) => unknown[])({
        pressed: true,
      }).at(-1),
    ).toEqual(expect.objectContaining({opacity: 0.5, position: 'absolute'}))
    expect(pressables[1].hitSlop).toBe(12)
    await tree.rerenderAsync(make())
    expect(mockMetric).toHaveBeenCalledTimes(1)
    await fireEventAsync.press(tree.getByLabelText('Find and invite friends'))
    await fireEventAsync.press(tree.getByLabelText('Dismiss'))
    expect(mockEvents).toEqual([
      ['invite:followersPromo:seen', {}],
      ['invite:followersPromo:press', {}],
      'press',
      ['invite:followersPromo:dismiss', {}],
      'dismiss',
    ])
    await tree.unmountAsync()
  })
})
