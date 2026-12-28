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
import {
  DraftsAnnouncement,
  enabled as draftsEnabled,
} from './DraftsAnnouncement'
import {
  enabled as groupEnabled,
  GroupChatsAnnouncement,
} from './GroupChatsAnnouncement'
import {type EnabledCheckProps} from './nuxUtils'
let mockNative = true,
  mockWeb = false,
  mockE2e = false
let mockBottom = 18,
  mockThemeName = 'light'
const mockAtoms = new Proxy(
  {},
  {
    get: (_target, key) => ({
      atom: String(key),
      ...(key === 'rounded_md' ? {borderRadius: 8} : {}),
    }),
  },
)
const mockTheme = {
  palette: {
    primary_100: 'one',
    primary_200: 'two',
    primary_400: 'handle',
    primary_500: 'group',
    primary_800: 'draft',
  },
  atoms: {text: {color: 'text'}, text_contrast_medium: {color: 'muted'}},
}
const mockEvents: unknown[] = []
let mockAfterClose: (() => void) | undefined
const mockControl = {
  close: jest.fn((callback?: () => void) => {
    mockEvents.push('close')
    mockAfterClose = callback
  }),
}
const mockDismiss = jest.fn(() => mockEvents.push('dismiss'))
const mockContext = {dismissActiveNux: mockDismiss}
const mockActionObject = {type: 'NAVIGATE', payload: {screen: 'Messages'}}
const mockAction = jest.fn((_params: unknown) => mockActionObject)
const mockDispatch = jest.fn((action: unknown) =>
  mockEvents.push(['dispatch', action]),
)
const mockNavigation = {dispatch: mockDispatch}
const mockAutoOpen = jest.fn((_control: unknown) => {})
const mockOuter = jest.fn(
  (_props: {onClose: () => void; nativeOptions: unknown}) => {},
)
const mockScroll = jest.fn(
  (_props: {
    contentContainerStyle: unknown[]
    style: unknown
    showsVerticalScrollIndicator?: boolean
  }) => {},
)
const mockFooter = jest.fn(
  (_props: {
    onLayout: (event: {nativeEvent: {layout: {height: number}}}) => void
    border: boolean
  }) => {},
)
const mockImage = jest.fn((_props: unknown) => {})
const mockGradient = jest.fn((_props: unknown) => {})
const mockHandle = jest.fn((_props: unknown) => {})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return mockNative
  },
  get IS_E2E() {
    return mockE2e
  },
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({...mockTheme, name: mockThemeName}),
  native: (s: unknown) => (mockNative ? s : undefined),
  web: (s: unknown) => (mockWeb ? s : undefined),
  platform: (options: Record<string, unknown>) =>
    mockWeb ? options.web : mockNative ? options.native : options.default,
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({bottom: mockBottom, top: 0, left: 0, right: 0}),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getMessagesNavigationAction: (params: unknown) => mockAction(params),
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
  ScrollableInner: ({
    children,
    footer,
    ...props
  }: PropsWithChildren<{
    footer?: React.ReactNode
    contentContainerStyle: unknown[]
    style: unknown
    showsVerticalScrollIndicator?: boolean
  }>) => {
    mockScroll(props)
    return (
      <MockView>
        {children}
        {footer}
      </MockView>
    )
  },
  FlatListFooter: ({
    children,
    ...props
  }: PropsWithChildren<{
    onLayout: (event: {nativeEvent: {layout: {height: number}}}) => void
    border: boolean
  }>) => {
    mockFooter(props)
    return <MockView>{children}</MockView>
  },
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
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconGroup', () => ({
  Group3_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconShield', () => ({
  Shield_Stroke2_Corner0_Rounded: () => null,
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
  '../../../../assets/images/groupchats_announcement_light.webp',
  () => 101,
)
jest.mock(
  '../../../../assets/images/groupchats_announcement_dark.webp',
  () => 102,
)
jest.mock(
  '../../../../assets/images/groupchats_announcement_dim.webp',
  () => 103,
)
jest.mock('../../../../assets/images/drafts_announcement_nux.webp', () => 104)
const i18n = setupI18n({locale: 'en', messages: {en}})
function props(date: string | undefined) {
  return {currentProfile: {createdAt: date}} as unknown as EnabledCheckProps
}
describe('group-chat and draft announcement controls', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockNative = true
    mockWeb = false
    mockE2e = false
    mockBottom = 18
    mockThemeName = 'light'
    mockEvents.length = 0
    mockAfterClose = undefined
  })
  test('preserves date cutoffs and native-only drafts eligibility', () => {
    expect(groupEnabled(props('2026-06-10T23:59:59.999Z'))).toBe(true)
    expect(groupEnabled(props('2026-06-11T00:00:00.000Z'))).toBe(false)
    expect(draftsEnabled(props('2026-02-04T23:59:59.999Z'))).toBe(true)
    expect(draftsEnabled(props('2026-02-05T00:00:00.000Z'))).toBe(false)
    expect(groupEnabled(props(undefined))).toBe(false)
    expect(draftsEnabled(props(undefined))).toBe(false)
    mockNative = false
    mockWeb = true
    expect(groupEnabled(props('2026-06-01'))).toBe(true)
    expect(draftsEnabled(props('2026-02-01'))).toBe(false)
    mockE2e = true
    expect(groupEnabled(props('2026-06-01'))).toBe(false)
    expect(draftsEnabled(props('2026-02-01'))).toBe(false)
  })
  test('group footer native height, measurement, each theme image and post-close dispatch identity', async () => {
    const make = () => (
      <I18nProvider i18n={i18n}>
        <GroupChatsAnnouncement />
      </I18nProvider>
    )
    const tree = await renderAsync(make())
    expect(mockOuter).toHaveBeenLastCalledWith(
      expect.objectContaining({nativeOptions: {fullHeight: true}}),
    )
    expect(mockAutoOpen).toHaveBeenLastCalledWith(mockControl)
    expect(mockScroll.mock.calls.at(-1)![0]).toEqual(
      expect.objectContaining({
        showsVerticalScrollIndicator: false,
        contentContainerStyle: [{atom: 'p_0'}, undefined, {paddingBottom: 142}],
      }),
    )
    expect(mockFooter.mock.calls.at(-1)![0].border).toBe(false)
    act(() =>
      mockFooter.mock.calls
        .at(-1)![0]
        .onLayout({nativeEvent: {layout: {height: 199.5}}}),
    )
    expect(
      mockScroll.mock.calls.at(-1)![0].contentContainerStyle.at(-1),
    ).toEqual({paddingBottom: 199.5})
    for (const [theme, source] of [
      ['light', 101],
      ['dark', 102],
      ['dim', 103],
      ['unknown', undefined],
    ] as const) {
      mockThemeName = theme
      await tree.rerenderAsync(make())
      expect(mockImage).toHaveBeenLastCalledWith(
        expect.objectContaining({
          source,
          accessibilityIgnoresInvertColors: true,
          useAppleWebpCodec: true,
          style: [{atom: 'w_full'}, {aspectRatio: 343 / 230}],
        }),
      )
    }
    await fireEventAsync.press(tree.getByLabelText('Start a group chat'))
    expect(mockEvents).toEqual(['close'])
    expect(mockAction).not.toHaveBeenCalled()
    expect(mockDispatch).not.toHaveBeenCalled()
    act(() => mockOuter.mock.calls.at(-1)![0].onClose())
    act(() => mockAfterClose?.())
    expect(mockAction).toHaveBeenCalledWith({pushToNewGroupChat: true})
    expect(mockDispatch.mock.calls[0][0]).toBe(mockActionObject)
    expect(mockEvents).toEqual([
      'close',
      'dismiss',
      ['dispatch', mockActionObject],
    ])
    await tree.unmountAsync()
  })
  test('group web/default footer height and drafts native/web controls', async () => {
    mockNative = false
    mockWeb = true
    const groupTree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <GroupChatsAnnouncement />
      </I18nProvider>,
    )
    expect(mockScroll.mock.calls.at(-1)![0].contentContainerStyle).toEqual([
      undefined,
      {atom: 'p_md'},
      {paddingBottom: 128},
    ])
    await groupTree.unmountAsync()
    mockWeb = false
    const defaultTree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <GroupChatsAnnouncement />
      </I18nProvider>,
    )
    expect(
      mockScroll.mock.calls.at(-1)![0].contentContainerStyle.at(-1),
    ).toEqual({paddingBottom: 0})
    await defaultTree.unmountAsync()
    mockNative = true
    const make = () => (
      <I18nProvider i18n={i18n}>
        <DraftsAnnouncement />
      </I18nProvider>
    )
    const draftTree = await renderAsync(make())
    expect(mockHandle).toHaveBeenLastCalledWith({fill: 'handle'})
    expect(mockGradient).toHaveBeenLastCalledWith(
      expect.objectContaining({colors: ['one', 'two'], locations: [0, 1]}),
    )
    expect(mockImage).toHaveBeenLastCalledWith(
      expect.objectContaining({source: 104, useAppleWebpCodec: true}),
    )
    expect(draftTree.getByText('Finally!')).toBeTruthy()
    await fireEventAsync.press(draftTree.getByLabelText('Close'))
    expect(mockEvents.at(-1)).toBe('close')
    await draftTree.unmountAsync()
    mockNative = false
    mockWeb = true
    const webTree = await renderAsync(make())
    expect(webTree.queryByLabelText('Close')).toBeNull()
    await webTree.unmountAsync()
  })
})
