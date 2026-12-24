import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {BookmarksAnnouncement} from './BookmarksAnnouncement'
import {enabled as liveEnabled, LiveNowBetaDialog} from './LiveNowBetaDialog'
import {type EnabledCheckProps} from './nuxUtils'
let mockWeb = false,
  mockE2e = false
const mockAtoms = new Proxy(
  {},
  {
    get: (_target, key) => ({
      atom: String(key),
      ...(key === 'rounded_md' ? {borderRadius: 8} : {}),
    }),
  },
)
const mockPalette = {
  primary_25: 'light25',
  primary_100: 'light100',
  primary_700: 'label700',
  primary_800: 'label800',
  primary_900: 'dark900',
  black: 'black',
}
let mockTheme = {
  name: 'light',
  palette: mockPalette,
  atoms: {shadow_md: {atom: 'shadow_md'}},
}
const mockAlpha = jest.fn(
  (color: string, opacity: number) => `${color}/${opacity}`,
)
const mockTransparent = jest.fn(
  (color: string, opacity: number) => `${color}/${opacity}`,
)
const mockSelect = jest.fn(
  (theme: string, options: Record<string, string>) => options[theme],
)
const mockControl = {close: jest.fn()}
const mockDismiss = jest.fn()
const mockContext = {dismissActiveNux: mockDismiss}
const mockAutoOpen = jest.fn((_control: unknown) => {})
const mockOuter = jest.fn(
  (_props: {onClose: () => void; nativeOptions: unknown}) => {},
)
const mockImage = jest.fn((_props: unknown) => {})
const mockGradient = jest.fn((_props: unknown) => {})
const mockHandle = jest.fn((_props: unknown) => {})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_E2E() {
    return mockE2e
  },
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  web: (s: unknown) => (mockWeb ? s : undefined),
  utils: {alpha: (color: string, opacity: number) => mockAlpha(color, opacity)},
  select: (theme: string, options: Record<string, string>) =>
    mockSelect(theme, options),
}))
jest.mock('#/alf/util/colorGeneration', () => ({
  transparentifyColor: (color: string, opacity: number) =>
    mockTransparent(color, opacity),
}))
jest.mock('#/components/dialogs/nuxs/NuxDialogs', () => ({
  useNuxDialogContext: () => mockContext,
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  useAutoOpen: (control: unknown) => mockAutoOpen(control),
  Outer: ({
    children,
    ...props
  }: PropsWithChildren<{onClose: () => void; nativeOptions: unknown}>) => {
    mockOuter(props)
    return <MockView>{children}</MockView>
  },
  Handle: (props: unknown) => {
    mockHandle(props)
    return null
  },
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  Close: () => null,
}))
jest.mock('expo-image', () => ({
  Image: (props: unknown) => {
    mockImage(props)
    return null
  },
}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: (props: unknown) => {
    mockGradient(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconSparkle', () => ({
  Sparkle_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBeaker', () => ({
  Beaker_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock(
  '../../../../assets/images/bookmarks_announcement_nux.webp',
  () => 105,
)
jest.mock('../../../../assets/images/live_now_beta.webp', () => 106)
const i18n = setupI18n({locale: 'en', messages: {en}})
describe('bookmark and live beta announcements', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockWeb = false
    mockE2e = false
    mockTheme = {
      name: 'light',
      palette: mockPalette,
      atoms: {shadow_md: {atom: 'shadow_md'}},
    }
  })
  test('optional live beta disable gate uses original receiver and short-circuit date', () => {
    const features = {
      LiveNowBetaDisable: 'disable-live',
      enabled: jest.fn(function (this: unknown, key: string) {
        expect(this).toBe(features)
        expect(key).toBe('disable-live')
        return false
      }),
    }
    const make = (createdAt: string | undefined) =>
      ({currentProfile: {createdAt}, features}) as unknown as EnabledCheckProps
    expect(liveEnabled(make('2026-01-15T23:59:59.999Z'))).toBe(true)
    expect(features.enabled).toHaveBeenCalledTimes(1)
    expect(liveEnabled(make('2026-01-16T00:00:00.000Z'))).toBe(false)
    expect(liveEnabled(make(undefined))).toBe(false)
    expect(features.enabled).toHaveBeenCalledTimes(1)
    features.enabled.mockReturnValue(true)
    expect(liveEnabled(make('2026-01-15'))).toBe(false)
    mockE2e = true
    expect(liveEnabled(make('2026-01-15'))).toBe(false)
    expect(features.enabled).toHaveBeenCalledTimes(2)
  })
  test('bookmark native shadow never calls alpha; web shadow uses original color and hides CTA', async () => {
    const make = () => (
      <I18nProvider i18n={i18n}>
        <BookmarksAnnouncement />
      </I18nProvider>
    )
    const tree = await renderAsync(make())
    expect(mockGradient).toHaveBeenLastCalledWith(
      expect.objectContaining({
        colors: ['light25', 'light100'],
        locations: [0, 1],
      }),
    )
    expect(mockImage).toHaveBeenLastCalledWith(
      expect.objectContaining({
        source: 105,
        useAppleWebpCodec: true,
        style: [{atom: 'w_full'}, {aspectRatio: 333 / 104}],
      }),
    )
    expect(mockTransparent).not.toHaveBeenCalled()
    expect(JSON.stringify(tree.toJSON())).toContain('"shadowOpacity":0.2')
    expect(JSON.stringify(tree.toJSON())).not.toContain('"shadowColor"')
    await fireEventAsync.press(tree.getByLabelText('Close'))
    expect(mockControl.close).toHaveBeenCalledTimes(1)
    act(() => mockOuter.mock.calls.at(-1)![0].onClose())
    expect(mockDismiss).toHaveBeenCalledTimes(1)
    await tree.unmountAsync()
    mockWeb = true
    const webTree = await renderAsync(make())
    expect(mockTransparent).toHaveBeenLastCalledWith('black', 0.2)
    expect(JSON.stringify(webTree.toJSON())).toContain(
      '0px 10px 15px -3px black/0.2',
    )
    expect(webTree.queryByLabelText('Close')).toBeNull()
    await webTree.unmountAsync()
  })
  test('live beta eagerly computes three shadow colors, memoizes by theme and retains native/web gradient and style', async () => {
    const make = () => (
      <I18nProvider i18n={i18n}>
        <LiveNowBetaDialog />
      </I18nProvider>
    )
    const tree = await renderAsync(make())
    expect(mockAlpha.mock.calls).toEqual([
      ['dark900', 0.4],
      ['light25', 0.4],
      ['light25', 0.4],
      ['light100', 0],
    ])
    expect(mockSelect).toHaveBeenLastCalledWith('light', {
      light: 'dark900/0.4',
      dark: 'light25/0.4',
      dim: 'light25/0.4',
    })
    expect(mockHandle).toHaveBeenLastCalledWith({fill: 'label700'})
    expect(mockGradient).toHaveBeenLastCalledWith(
      expect.objectContaining({colors: ['light100', 'light100/0']}),
    )
    expect(mockImage).toHaveBeenLastCalledWith(
      expect.objectContaining({
        source: 106,
        useAppleWebpCodec: true,
        style: [{atom: 'w_full'}, {aspectRatio: 652 / 211}],
      }),
    )
    expect(JSON.stringify(tree.toJSON())).toContain(
      '"shadowColor":"dark900/0.4"',
    )
    mockTheme = {...mockTheme, name: 'dark'}
    await tree.rerenderAsync(make())
    expect(JSON.stringify(tree.toJSON())).toContain(
      '"shadowColor":"light25/0.4"',
    )
    expect(mockSelect).toHaveBeenCalledTimes(2)
    await tree.rerenderAsync(make())
    expect(mockSelect).toHaveBeenCalledTimes(2)
    await tree.unmountAsync()
    mockWeb = true
    mockTheme = {...mockTheme, name: 'dim'}
    const webTree = await renderAsync(make())
    expect(JSON.stringify(webTree.toJSON())).toContain(
      '0px 10px 15px -3px light25/0.4',
    )
    expect(webTree.queryByLabelText('Close')).toBeNull()
    await webTree.unmountAsync()
  })
})
