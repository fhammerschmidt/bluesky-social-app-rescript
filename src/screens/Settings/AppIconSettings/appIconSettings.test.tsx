import {type ComponentProps, type PropsWithChildren} from 'react'
import {Alert, Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync, renderHook} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {AppIconSettingsScreen} from '../AppIconSettings'
import {AppIconImage} from './AppIconImage'
import {SettingsListItem} from './SettingsListItem'
import {useAppIconSets} from './useAppIconSets'
import {useCurrentAppIcon} from './useCurrentAppIcon'

let mockAndroid = false
let mockInternal = true
let mockIcon: string | false = 'DEFAULT'
const mockGet = jest.fn(() => mockIcon)
const mockSet = jest.fn((name: string | null) => {
  mockIcon = name ?? 'DEFAULT'
  return mockIcon
})
const mockFocus = jest.fn((_callback: () => void) => {})
const mockGroup = jest.fn(
  (
    _props: PropsWithChildren<{
      label: string
      values: string[]
      onChange: (values: string[]) => void
      maxSelections: number
      type: string
    }>,
  ) => {},
)
const mockPress = jest.fn(
  (
    _props: PropsWithChildren<{
      accessibilityLabel: string
      onPress: () => void
      accessibilityHint: string
      targetScale: number
    }>,
  ) => {},
)
const mockImage = jest.fn(
  (_props: {
    source: unknown
    style: unknown
    accessibilityIgnoresInvertColors: boolean
  }) => {},
)
const mockLink = jest.fn((_props: {to: string; label: string}) => {})
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
jest.mock('#/env', () => ({
  get IS_ANDROID() {
    return mockAndroid
  },
  get IS_INTERNAL() {
    return mockInternal
  },
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({atoms: mockAtoms}),
  platform: (values: {ios: unknown; android: unknown}) =>
    mockAndroid ? values.android : values.ios,
}))
jest.mock('@bsky.app/expo-dynamic-app-icon', () => ({
  getAppIcon: () => mockGet(),
  setAppIcon: (name: string | null) => mockSet(name),
}))
jest.mock('@react-navigation/native', () => ({
  useFocusEffect: (callback: () => void) => mockFocus(callback),
}))
jest.mock('#/components/Layout', () => ({
  Screen: ({children}: PropsWithChildren) => <>{children}</>,
  Header: {
    Outer: ({children}: PropsWithChildren) => <>{children}</>,
    BackButton: () => null,
    Content: ({children}: PropsWithChildren) => <>{children}</>,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => null,
  },
  Content: ({children}: PropsWithChildren) => <>{children}</>,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/forms/Toggle', () => ({
  Group: (props: Parameters<typeof mockGroup>[0]) => {
    mockGroup(props)
    return <>{props.children}</>
  },
  Item: ({
    children,
  }: {
    children: (interaction: {
      hovered: boolean
      pressed: boolean
    }) => React.ReactNode
  }) => <>{children({hovered: false, pressed: false})}</>,
  Radio: () => null,
}))
jest.mock('#/lib/custom-animations/PressableScale', () => ({
  PressableScale: (props: Parameters<typeof mockPress>[0]) => {
    mockPress(props)
    return <>{props.children}</>
  },
}))
jest.mock('expo-image', () => ({
  Image: (props: Parameters<typeof mockImage>[0]) => {
    mockImage(props)
    return null
  },
}))
jest.mock('#/screens/Settings/components/SettingsList', () => ({
  LinkItem: (props: PropsWithChildren<{to: string; label: string}>) => {
    mockLink(props)
    return <MockView>{props.children}</MockView>
  },
  ItemIcon: () => null,
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  LinkItemComponent$make: (
    props: PropsWithChildren<{to: string; label: string}>,
  ) => {
    mockLink(props)
    return <MockView>{props.children}</MockView>
  },
  ItemIconComponent$make: () => null,
  ItemTextComponent$make: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/icons/SvgIconShapes', () => ({
  Shapes_Stroke2_Corner0_Rounded: () => null,
}))

const i18n = setupI18n({locale: 'en', messages: {en}})
const wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const routeProps = {} as ComponentProps<typeof AppIconSettingsScreen>

beforeEach(() => {
  jest.clearAllMocks()
  mockAndroid = false
  mockInternal = true
  mockIcon = 'DEFAULT'
})
afterEach(() => jest.restoreAllMocks())

describe('App Icon Settings', () => {
  const Screen = AppIconSettingsScreen,
    useSets = useAppIconSets,
    useCurrent = useCurrentAppIcon,
    IconImage = AppIconImage,
    Item = SettingsListItem
  it('keeps icon order, translated labels, memoization and focused fallback', () => {
    const sets = renderHook(useSets, {wrapper})
    expect(sets.result.current.defaults.map(x => [x.id, x.name])).toEqual([
      ['default_light', 'Light'],
      ['default_dark', 'Dark'],
    ])
    expect(sets.result.current.core.map(x => x.id)).toEqual([
      'core_aurora',
      'core_sunrise',
      'core_sunset',
      'core_midnight',
      'core_flat_blue',
      'core_flat_white',
      'core_flat_black',
      'core_classic',
    ])
    const prior = sets.result.current
    sets.rerender(undefined)
    expect(sets.result.current).toBe(prior)
    const current = renderHook(useCurrent, {wrapper})
    expect(current.result.current.id).toBe('default_light')
    const focus = mockFocus.mock.lastCall![0]
    mockIcon = 'core_sunset'
    act(() => focus())
    expect(current.result.current.id).toBe('core_sunset')
    expect(mockFocus.mock.lastCall![0]).toBe(focus)
    mockIcon = 'unknown'
    act(() => focus())
    expect(current.result.current.id).toBe('default_light')
  })
  it('changes radios directly on iOS, preserving image shortcut state', async () => {
    const view = await renderAsync(<Screen {...routeProps} />, {wrapper})
    expect(
      mockGroup.mock.calls.map(([p]) => [
        p.label,
        p.values,
        p.maxSelections,
        p.type,
      ]),
    ).toEqual([
      ['Default icons', ['default_light'], 1, 'radio'],
      ['Bluesky+ icons', ['default_light'], 1, 'radio'],
    ])
    act(() => mockGroup.mock.calls[0][0].onChange([]))
    expect(mockSet).not.toHaveBeenCalled()
    act(() => mockGroup.mock.calls[0][0].onChange(['default_dark']))
    expect(mockSet).toHaveBeenLastCalledWith('default_dark')
    expect(mockGroup.mock.lastCall![0].values).toEqual(['default_dark'])
    act(() =>
      mockPress.mock.calls
        .find(([p]) => p.accessibilityLabel === 'Light')![0]
        .onPress(),
    )
    expect(mockSet).toHaveBeenLastCalledWith('default_light')
    expect(mockGroup.mock.lastCall![0].values).toEqual(['default_dark'])
    act(() => mockGroup.mock.lastCall![0].onChange(['default_light']))
    expect(mockSet).toHaveBeenLastCalledWith(null)
    expect(mockGroup.mock.lastCall![0].values).toEqual(['default_light'])
    await view.unmountAsync()
  })
  it('confirms Android radio and image actions, preserving cancellation and unknown labels', async () => {
    mockAndroid = true
    mockInternal = false
    const alert = jest.spyOn(Alert, 'alert').mockImplementation(() => {})
    await renderAsync(<Screen {...routeProps} />, {wrapper})
    expect(mockGroup).toHaveBeenCalledTimes(1)
    act(() => mockGroup.mock.lastCall![0].onChange(['default_dark']))
    expect(alert.mock.lastCall!.slice(0, 2)).toEqual([
      'Change app icon to "Dark"',
      'The app will be restarted',
    ])
    expect(alert.mock.lastCall![2]!.map(b => [b.text, b.style])).toEqual([
      ['Cancel', 'cancel'],
      ['OK', 'default'],
    ])
    expect(mockSet).not.toHaveBeenCalled()
    act(() => {
      void alert.mock.lastCall![2]![1].onPress?.()
    })
    expect(mockSet).toHaveBeenLastCalledWith('default_dark')
    act(() => mockGroup.mock.lastCall![0].onChange(['unknown']))
    expect(alert.mock.lastCall![0]).toBe('Change app icon')
    act(() =>
      mockPress.mock.calls
        .find(([p]) => p.accessibilityLabel === 'Light')![0]
        .onPress(),
    )
    expect(mockSet).toHaveBeenCalledTimes(1)
    act(() => {
      void alert.mock.lastCall![2]![1].onPress?.()
    })
    expect(mockSet).toHaveBeenLastCalledWith('default_light')
    expect(mockGroup.mock.lastCall![0].values).toEqual(['default_dark'])
  })
  it('evaluates both image callbacks and selects the platform image and radius', async () => {
    const icon = {
      id: 'default_light',
      name: 'Light',
      iosImage: jest.fn(() => ({uri: 'ios.png'})),
      androidImage: jest.fn(() => ({uri: 'android.png'})),
    }
    const view = await renderAsync(<IconImage icon={icon} size={40} />, {
      wrapper,
    })
    expect(mockImage.mock.lastCall![0]).toEqual({
      source: {uri: 'ios.png'},
      style: [
        {width: 40, height: 40},
        {borderRadius: 8},
        {atom: 'curve_continuous'},
        {atom: 'border_contrast_medium'},
        {atom: 'border'},
      ],
      accessibilityIgnoresInvertColors: true,
    })
    expect(icon.iosImage).toHaveBeenCalledTimes(1)
    expect(icon.androidImage).toHaveBeenCalledTimes(1)
    await view.unmountAsync()
    mockAndroid = true
    await renderAsync(<IconImage icon={icon} size={40} />, {wrapper})
    expect(mockImage.mock.lastCall![0]).toMatchObject({
      source: {uri: 'android.png'},
      style: [
        {width: 40, height: 40},
        {atom: 'rounded_full'},
        {atom: 'curve_continuous'},
        {atom: 'border_contrast_medium'},
        {atom: 'border'},
      ],
    })
    expect(icon.iosImage).toHaveBeenCalledTimes(2)
    expect(icon.androidImage).toHaveBeenCalledTimes(2)
  })
  it('keeps the independent settings row route and preview', async () => {
    await renderAsync(<Item />, {wrapper})
    expect(mockLink.mock.lastCall![0]).toMatchObject({
      to: '/settings/app-icon',
      label: 'App Icon',
    })
    expect(mockImage.mock.lastCall![0]).toMatchObject({
      style: [
        {width: 60, height: 60},
        {borderRadius: 12},
        {atom: 'curve_continuous'},
        {atom: 'border_contrast_medium'},
        {atom: 'border'},
      ],
    })
  })
})
it('preserves the explicit web-only screen rejection and absent settings item', () => {
  const {AppIconSettingsScreen: Web} = jest.requireActual<
    typeof import('../AppIconSettings')
  >('../AppIconSettings.web.res.js')
  const {SettingsListItem: WebItem} = jest.requireActual<
    typeof import('./SettingsListItem')
  >('./SettingsListItem.web.res.js')
  expect(() => Web(routeProps)).toThrow('Not supported on web')
  expect(WebItem()).toBeNull()
  expect(mockGet).not.toHaveBeenCalled()
})
