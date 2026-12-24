import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ActivitySubscriptionsNUX} from './ActivitySubscriptions'
import {InitialVerificationAnnouncement} from './InitialVerificationAnnouncement'
let mockNative = true,
  mockWeb = false,
  mockGtMobile = true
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
    primary_25: 'light25',
    primary_100: 'light100',
    primary_700: 'label700',
    primary_800: 'label800',
  },
  atoms: {
    bg_contrast_25: {backgroundColor: 'bg25'},
    shadow_md: {atom: 'shadow_md'},
  },
}
const mockControl = {close: jest.fn()}
const mockDismiss = jest.fn()
const mockContext = {dismissActiveNux: mockDismiss}
const mockAutoOpen = jest.fn((_control: unknown) => {})
const mockOuter = jest.fn(
  (_props: {onClose: () => void; nativeOptions?: unknown}) => {},
)
const mockScroll = jest.fn(
  (_props: {style: unknown; contentContainerStyle?: unknown}) => {},
)
const mockImage = jest.fn((_props: unknown) => {})
const mockLink = jest.fn((_props: unknown) => {})
const mockMetric = jest.fn((_name: string, _params: unknown) => {})
const mockIcon = jest.fn((_props: unknown) => {})
const mockSpan = jest.fn((_props: unknown) => {})
const mockUrl = 'https://bsky.social/about/blog/04-21-2025-verification'
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/lib/constants', () => ({
  urls: {
    website: {
      blog: {
        get initialVerificationAnnouncement() {
          return mockUrl
        },
      },
    },
  },
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtMobile: mockGtMobile}),
  web: (style: unknown) => (mockWeb ? style : undefined),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/components/dialogs/nuxs/NuxDialogs', () => ({
  useNuxDialogContext: () => mockContext,
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  useAutoOpen: (control: unknown) => mockAutoOpen(control),
  Outer: ({
    children,
    ...props
  }: PropsWithChildren<{onClose: () => void; nativeOptions?: unknown}>) => {
    mockOuter(props)
    return <MockView>{children}</MockView>
  },
  Handle: () => null,
  ScrollableInner: ({
    children,
    ...props
  }: PropsWithChildren<{style: unknown; contentContainerStyle?: unknown}>) => {
    mockScroll(props)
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
jest.mock('#/components/icons/SvgIconSparkle', () => ({
  Sparkle_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconVerifierCheck', () => ({
  VerifierCheck: (props: unknown) => {
    mockIcon(props)
    return null
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Span: ({children, ...props}: PropsWithChildren<Record<string, unknown>>) => {
    mockSpan(props)
    return <MockText testID="verified-span">{children}</MockText>
  },
}))
type PressProps = PropsWithChildren<{
  label: string
  onPress: () => void
  [key: string]: unknown
}>
jest.mock('#/components/Button', () => ({
  Button: ({label, onPress, children}: PressProps) => (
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
jest.mock(
  '../../../../assets/images/initial_verification_announcement_1.png',
  () => 107,
)
jest.mock(
  '../../../../assets/images/initial_verification_announcement_2.png',
  () => 108,
)
jest.mock(
  '../../../../assets/images/activity_notifications_announcement.webp',
  () => 109,
)
describe('verification and activity introduction controls', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockNative = true
    mockWeb = false
    mockGtMobile = true
  })
  test('verification exact asset/codec, localized styled trusted-verifier span, link metric and native CTA', async () => {
    const i18n = setupI18n({locale: 'en', messages: {en, de}})
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <InitialVerificationAnnouncement />
      </I18nProvider>,
    )
    expect(mockOuter.mock.calls.at(-1)![0]).not.toHaveProperty('nativeOptions')
    expect(mockAutoOpen).toHaveBeenLastCalledWith(mockControl)
    expect(mockImage.mock.calls[0][0]).toEqual(
      expect.objectContaining({
        source: 107,
        useAppleWebpCodec: true,
        style: [{aspectRatio: 353 / 160}],
      }),
    )
    expect(mockImage.mock.calls[1][0]).toEqual(
      expect.objectContaining({
        source: 108,
        useAppleWebpCodec: true,
        style: [{aspectRatio: 353 / 196}],
      }),
    )
    expect(mockIcon).toHaveBeenLastCalledWith({width: 14})
    expect(mockSpan).toHaveBeenLastCalledWith({
      style: [{atom: 'font_semi_bold'}],
    })
    expect(tree.getByTestId('verified-span').props.children).toBe(
      'trusted verifiers',
    )
    expect(mockLink).toHaveBeenLastCalledWith(
      expect.objectContaining({
        to: mockUrl,
        overridePresentation: true,
        size: 'small',
        variant: 'solid',
        color: 'primary',
        style: [{atom: 'justify_center'}, {atom: 'w_full'}],
      }),
    )
    await fireEventAsync.press(tree.getByLabelText('Read blog post'))
    expect(mockMetric).toHaveBeenLastCalledWith('verification:learn-more', {
      location: 'initialAnnouncementeNux',
    })
    await fireEventAsync.press(tree.getByLabelText('Close'))
    expect(mockControl.close).toHaveBeenCalledTimes(1)
    await act(async () => {
      i18n.activate('de')
      await Promise.resolve()
    })
    expect(tree.getByTestId('verified-span').props.children).toBe(
      'vertrauenswürdige Verifizierer',
    )
    expect(mockSpan).toHaveBeenLastCalledWith({
      style: [{atom: 'font_semi_bold'}],
    })
    await tree.unmountAsync()
  })
  test('verification web breakpoint style and no native button, exact false narrow breakpoint', async () => {
    mockNative = false
    mockWeb = true
    const i18n = setupI18n({locale: 'en', messages: {en}})
    const make = () => (
      <I18nProvider i18n={i18n}>
        <InitialVerificationAnnouncement />
      </I18nProvider>
    )
    const tree = await renderAsync(make())
    expect(mockScroll.mock.calls.at(-1)![0].style).toEqual([
      {atom: 'w_full'},
      {width: 'auto', maxWidth: 400, minWidth: 200},
    ])
    expect(tree.queryByLabelText('Close')).toBeNull()
    mockGtMobile = false
    await tree.rerenderAsync(make())
    expect(mockScroll.mock.calls.at(-1)![0].style).toEqual([
      {atom: 'w_full'},
      false,
    ])
    await tree.unmountAsync()
  })
  test('activity announcement native/web layout, original static image and close', async () => {
    const i18n = setupI18n({locale: 'en', messages: {en}})
    const make = () => (
      <I18nProvider i18n={i18n}>
        <ActivitySubscriptionsNUX />
      </I18nProvider>
    )
    const tree = await renderAsync(make())
    expect(mockImage).toHaveBeenLastCalledWith(
      expect.objectContaining({
        source: 109,
        useAppleWebpCodec: true,
        style: [{atom: 'w_full'}, {aspectRatio: 398 / 268}],
      }),
    )
    expect(mockScroll.mock.calls.at(-1)![0].style).toEqual([undefined])
    expect(JSON.stringify(tree.toJSON())).toContain('"paddingTop":48')
    await fireEventAsync.press(tree.getByLabelText('Close'))
    expect(mockControl.close).toHaveBeenCalledTimes(1)
    await tree.unmountAsync()
    mockNative = false
    mockWeb = true
    const webTree = await renderAsync(make())
    expect(mockScroll.mock.calls.at(-1)![0].style).toEqual([{maxWidth: 400}])
    expect(JSON.stringify(webTree.toJSON())).toContain('"paddingTop":24')
    expect(webTree.queryByLabelText('Close')).toBeNull()
    await webTree.unmountAsync()
  })
})
