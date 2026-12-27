import {type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {NewskieDialog} from '../NewskieDialog'
import {getJoinMessage} from './newskieUtils'

let mockNative = true
let mockHover = false
let mockAccount: {did: string} | null | undefined
let mockModeration: object | undefined
let mockBlur = false
const mockUi = jest.fn((_name: string) => ({blur: mockBlur}))
const mockModerate = jest.fn((_profile: unknown, _opts: unknown) => ({
  ui: mockUi,
}))
const mockIcon = jest.fn((_p: Record<string, unknown>) => {})
const mockButtons = jest.fn((_p: Record<string, unknown>) => {})
const mockLink = jest.fn((_p: Record<string, unknown>) => {})
const mockCard = jest.fn((_p: Record<string, unknown>) => {})
const mockOpen = jest.fn()
const mockClose = jest.fn()
const mockControl = {open: mockOpen, close: mockClose}

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    palette: {yellow: '#ff0'},
    atoms: {border_contrast_low: {borderColor: '#ddd'}},
  }),
  web: (value: unknown) => (mockNative ? undefined : value),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: (profile: unknown, opts: unknown) =>
    mockModerate(profile, opts),
}))
jest.mock('#/components/icons/SvgIconNewskie', () => ({
  Newskie: (props: Record<string, unknown>) => {
    'use no memo'
    mockIcon(props)
    return <MockText>ICON</MockText>
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogContext: () => mockControl,
  useDialogControl: () => mockControl,
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    ...props
  }: {
    children:
      ReactNode | ((p: {hovered: boolean; pressed: boolean}) => ReactNode)
  } & Record<string, unknown>) => {
    'use no memo'
    mockButtons(props)
    const rendered =
      typeof children === 'function'
        ? children({hovered: mockHover, pressed: false})
        : children
    return (
      <MockPressable
        accessibilityLabel={props.label as string}
        accessibilityHint=""
        disabled={props.disabled as boolean | undefined}>
        {rendered}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/StarterPack/StarterPackCard', () => {
  const Card = (p: Record<string, unknown>) => {
    'use no memo'
    mockCard(p)
    return <MockText>PACK</MockText>
  }
  return {
    Link: ({
      children,
      ...props
    }: PropsWithChildren<Record<string, unknown>>) => {
      'use no memo'
      mockLink(props)
      return <MockView>{children}</MockView>
    },
    Card,
    CardView$make: Card,
  }
})
const now = Date.parse('2026-09-01T12:00:00Z')
const day = 86400000
const pack = {
  uri: 'at://did:plc:user/app.bsky.graph.starterpack/foo',
  creator: {did: 'did:plc:owner', handle: 'owner.test'},
}
const profile = {
  did: 'did:plc:user',
  handle: 'user.test',
  displayName: '  Name ✓  ',
} as Parameters<typeof NewskieDialog>[0]['profile']
const cases = [
  {
    created: now - 7 * day - 999,
    visible: true,
    self: false,
    starter: false,
    moderation: false,
  },
  {
    created: now - 7 * day - 1000,
    visible: false,
    self: false,
    starter: false,
    moderation: false,
  },
  {
    created: now + 60000,
    visible: true,
    self: false,
    starter: true,
    moderation: false,
  },
  {
    created: now - 5000,
    visible: true,
    self: true,
    starter: true,
    moderation: true,
  },
  {
    created: now - 6000,
    visible: true,
    self: false,
    starter: false,
    moderation: true,
  },
  {
    created: undefined,
    visible: false,
    self: false,
    starter: false,
    moderation: false,
  },
]
async function compare(
  C: typeof NewskieDialog,
  locale: 'en' | 'de',
  native: boolean,
) {
  const trace: unknown[] = []
  jest.useFakeTimers()
  jest.setSystemTime(now)
  mockNative = native
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
  for (const config of cases) {
    jest.clearAllMocks()
    mockHover = config.self
    mockAccount = config.self ? {did: profile.did} : null
    mockModeration = config.moderation ? {} : undefined
    mockBlur = config.moderation && !config.self
    const p = {
      ...profile,
      createdAt:
        config.created === undefined
          ? undefined
          : new Date(config.created).toISOString(),
      joinedViaStarterPack: config.starter ? pack : undefined,
    } as typeof profile
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <C profile={p} disabled={config.self} />
      </I18nProvider>,
    )
    expect(!!tree.queryAllByText('ICON').length).toBe(config.visible)
    if (config.visible) {
      const button = mockButtons.mock.calls[0][0]
      expect(button.onPress).toBe(mockOpen)
      expect(button.disabled).toBe(config.self)
      expect(mockIcon.mock.calls[0][0].style).toEqual({
        opacity: config.self ? 0.5 : 1,
      })
      act(() => (button.onPress as () => void)())
      expect(mockOpen).toHaveBeenCalledTimes(1)
      if (native) {
        act(() => (mockButtons.mock.lastCall![0].onPress as () => void)())
        expect(mockClose).toHaveBeenCalledTimes(1)
      }
      if (config.starter) {
        expect(mockLink.mock.lastCall![0].starterPack).toBe(pack)
        expect(mockCard.mock.lastCall![0].starterPack).toBe(pack)
        expect(mockLink.mock.lastCall![0].onPress).toEqual(expect.any(Function))
      }
      expect(mockModerate).toHaveBeenCalledTimes(config.moderation ? 1 : 0)
      if (config.moderation)
        expect(mockUi).toHaveBeenLastCalledWith('displayName')
    }
    trace.push({
      tree: JSON.stringify(tree.toJSON()),
      icons: mockIcon.mock.calls,
      buttons: mockButtons.mock.calls.map(([p]) => ({
        disabled: p.disabled,
        label: p.label,
        size: p.size,
      })),
      moderation: mockUi.mock.calls,
      opened: mockOpen.mock.calls.length,
      closed: mockClose.mock.calls.length,
    })
    await tree.unmountAsync()
  }
  jest.useRealTimers()
  return trace
}
test.each([
  ['en', true],
  ['de', true],
  ['en', false],
  ['de', false],
] as const)(
  'newskie join period, localized text, exact callback and profile identity (%s native=%s)',
  async (locale, native) => {
    await compare(NewskieDialog, locale, native)
  },
)
test('invalid join date retains the original RangeError', () => {
  i18n.loadAndActivate({locale: 'en', messages: en})
  expect(() =>
    getJoinMessage({
      i18n,
      profileName: 'Alice',
      isMe: false,
      joinedViaStarterPack: false,
      now,
      createdAt: 'invalid',
    }),
  ).toThrow(RangeError)
})

test('age eligibility keeps the original mount-time clock on rerender', async () => {
  jest.useFakeTimers()
  mockNative = true
  mockAccount = undefined
  mockModeration = undefined
  i18n.loadAndActivate({locale: 'en', messages: en})
  const p = {
    ...profile,
    createdAt: new Date(now - 6 * day).toISOString(),
  } as typeof profile
  {
    const C = NewskieDialog
    jest.setSystemTime(now)
    const element = () => (
      <I18nProvider i18n={i18n}>
        <C profile={p} />
      </I18nProvider>
    )
    const tree = await renderAsync(element())
    expect(tree.getAllByText('ICON').length).toBe(2)
    jest.setSystemTime(now + 2 * day)
    await tree.rerenderAsync(element())
    expect(tree.getAllByText('ICON').length).toBe(2)
    await tree.unmountAsync()
    const newer = await renderAsync(element())
    expect(newer.queryByText('ICON')).toBeNull()
    await newer.unmountAsync()
  }
  jest.useRealTimers()
})
