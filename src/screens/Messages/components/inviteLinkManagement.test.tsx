import {
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {parseConvoView} from '#/components/dms/util'
import {type chat} from '#/lexicons'
import {CopyTextButton} from './CopyTextButton'
import {EditTextButton} from './EditTextButton'
import {InviteLinkDialog} from './InviteLinkDialog'

const date = '2026-01-01T00:00:00.000Z'
const owner = {
  did: 'did:plc:owner' as const,
  handle: 'owner.test' as const,
  displayName: 'Owner',
  kind: {
    $type: 'chat.bsky.actor.defs#groupConvoMember' as const,
    role: 'owner' as const,
  },
}
const opts: ModerationOpts = {
  userDid: owner.did,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const enabled: chat.bsky.group.defs.JoinLinkView = {
  code: 'AbC1234',
  createdAt: date,
  enabledStatus: 'enabled',
  joinRule: 'anyone',
  requireApproval: false,
}
function group(link?: chat.bsky.group.defs.JoinLinkView) {
  const result = parseConvoView(
    {
      id: 'g',
      rev: 'r',
      members: [owner],
      muted: false,
      unreadCount: 0,
      kind: {
        $type: 'chat.bsky.convo.defs#groupConvo',
        name: 'Group',
        createdAt: date,
        lockStatus: 'unlocked',
        memberCount: 1,
        memberLimit: 10,
        lockStatusModerationOverride: false,
        ...(link ? {joinLink: link} : {}),
      },
    },
    owner.did,
  )
  if (result?.kind !== 'group') throw new Error('test group')
  return result
}
const mockEvents: unknown[] = []
const mockCopy = jest.fn((value: string) => {
  mockEvents.push(['copy', value])
  return Promise.resolve()
})
const mockShare = jest.fn((value: string) => {
  mockEvents.push(['share', value])
  return Promise.resolve()
})
const mockOpenComposer = jest.fn((value: unknown) =>
  mockEvents.push(['composer', value]),
)
const mockMetric = jest.fn((...args: unknown[]) =>
  mockEvents.push(['metric', ...args]),
)
const mockToast = jest.fn((...args: unknown[]) =>
  mockEvents.push(['toast', ...args]),
)
type Options = {onSuccess?: () => void; onError: () => void}
const mockOptions: Record<string, Options> = {}
function mockMutation(name: string, id: string, options: Options) {
  mockOptions[name] = options
  return {
    mutate: (...args: unknown[]) => mockEvents.push([name, id, ...args]),
    isPending: false,
  }
}
let mockReduced = false
const mockAnimation = {duration: jest.fn((n: number) => ({n}))}
const mockButton = jest.fn((_props: unknown) => {})
const mockContext = {pressed: false, hovered: false, focused: false}
const mockCloseCallback = jest.fn((_callback?: () => void) => {})
const control: DialogControlProps = {
  id: 'invite',
  ref: {current: null},
  open: jest.fn(),
  close: callback => {
    mockEvents.push(['close'])
    mockCloseCallback(callback)
  },
}
const mockDialogProps = jest.fn((_props: {onClose: () => void}) => {})
const mockTheme = {
  atoms: {
    text_contrast_high: {color: '#111'},
    text_contrast_low: {color: '#222'},
    text_contrast_medium: {color: '#333'},
    text: {color: '#444'},
    bg: {backgroundColor: '#fff'},
    border_contrast_low: {borderColor: '#bbb'},
    bg_contrast_50: {backgroundColor: '#ccc'},
  },
  palette: {negative_500: '#ff0000'},
}
jest.mock('#/alf', () => ({
  atoms: {},
  platform: (p: {default: unknown}) => p.default,
  native: (p: unknown) => p,
  web: () => undefined,
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => ({openComposer: mockOpenComposer}),
}))
jest.mock('#/lib/sharing', () => ({
  shareUrl: (value: string) => mockShare(value),
}))
jest.mock('#/lib/strings/time', () => ({
  formatDateTime: jest.fn((_i18n: unknown, d: Date) => d.toISOString()),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('expo-clipboard', () => ({setStringAsync: mockCopy}))
jest.mock('expo-image', () => ({
  Image: () => mockCreateElement(MockText, null, 'info image'),
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {View: MockView},
  useReducedMotion: () => mockReduced,
  ZoomIn: mockAnimation,
  FadeOutUp: mockAnimation,
}))
jest.mock('#/state/queries/messages/create-join-link', () => ({
  useCreateJoinLink: (id: string, options: Options) =>
    mockMutation('create', id, options),
}))
jest.mock('#/state/queries/messages/edit-join-link', () => ({
  useEditJoinLink: (id: string, options: Options) =>
    mockMutation('edit', id, options),
}))
jest.mock('#/state/queries/messages/disable-join-link', () => ({
  useDisableJoinLink: (id: string, options: Options) =>
    mockMutation('disable', id, options),
}))
jest.mock('#/state/queries/messages/enable-join-link', () => ({
  useEnableJoinLink: (id: string, options: Options) =>
    mockMutation('enable', id, options),
}))
jest.mock('#/components/Dialog', () => ({
  Outer: (props: PropsWithChildren<{onClose: () => void}>) => {
    mockDialogProps(props)
    return mockCreateElement(MockView, null, props.children)
  },
  ScrollableInner: ({
    header,
    children,
  }: PropsWithChildren<{header: ReactNode}>) =>
    mockCreateElement(MockView, null, header, children),
  Handle: () => null,
  Close: () => null,
}))
jest.mock('#/components/Button', () => {
  const Button = (
    props: PropsWithChildren<{
      label: string
      disabled?: boolean
      onPress: () => void
      children: ReactNode | ((context: unknown) => ReactNode)
    }>,
  ) => {
    mockButton(props)
    return mockCreateElement(
      MockPressable,
      {
        accessibilityLabel: props.label,
        disabled: props.disabled,
        onPress: props.onPress,
      },
      typeof props.children === 'function'
        ? props.children(mockContext)
        : props.children,
    )
  }
  return {
    Button,
    StackedButton: Button,
    ButtonIcon: () => mockCreateElement(MockText, null, 'icon'),
    ButtonText: ({children}: PropsWithChildren) =>
      mockCreateElement(MockText, null, children),
  }
})
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/forms/Toggle', () => ({
  Group: ({
    children,
    onChange,
  }: PropsWithChildren<{onChange: (values: string[]) => void}>) => [
    mockCreateElement(MockPressable, {
      key: 'approval',
      accessibilityLabel: 'select followed approval',
      onPress: () => onChange(['followedByOwner:requireApproval']),
    }),
    mockCreateElement(MockPressable, {
      key: 'anyone',
      accessibilityLabel: 'select anyone',
      onPress: () => onChange(['anyone']),
    }),
    mockCreateElement(MockView, {key: 'children'}, children),
  ],
  Item: ({children}: {children: (state: {selected: boolean}) => ReactNode}) =>
    children({selected: true}),
  RadioWithLabel: ({label}: {label: string}) =>
    mockCreateElement(MockText, null, label),
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLinkBroken_Stroke2_Corner0_Rounded: () => null,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function dialog(link?: chat.bsky.group.defs.JoinLinkView, isOwner = true) {
  return wrap(
    <InviteLinkDialog
      convo={group(link)}
      owner={owner}
      isOwner={isOwner}
      control={control}
      moderationOpts={opts}
    />,
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockReduced = false
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})
afterEach(() => jest.useRealTimers())

test('creates and edits using rule-key synchronization, keeps local edits across identity-only refreshes', async () => {
  const result = await renderAsync(dialog())
  expect(result.getByText('info image')).toBeTruthy()
  expect(
    result.getByText('Group chats can only have a maximum of 10 people.'),
  ).toBeTruthy()
  fireEvent.press(result.getByLabelText('Get started'))
  fireEvent.press(result.getByLabelText('select followed approval'))
  fireEvent.press(result.getByLabelText('Generate invite link'))
  expect(mockEvents).toEqual([
    ['create', 'g', {joinRule: 'followedByOwner', requireApproval: true}],
  ])
  act(() => mockOptions.create?.onSuccess?.())
  expect(mockEvents.at(-1)).toEqual([
    'metric',
    'groupchat:owner:inviteLink:create',
    {convoId: 'g'},
  ])
  await result.rerenderAsync(dialog(enabled))
  fireEvent.press(result.getByLabelText('Edit link settings'))
  fireEvent.press(result.getByLabelText('select followed approval'))
  await result.rerenderAsync(dialog({...enabled, code: 'changed'}))
  fireEvent.press(result.getByLabelText('Update invite link'))
  expect(mockEvents.at(-1)).toEqual([
    'edit',
    'g',
    {joinRule: 'followedByOwner', requireApproval: true},
  ])
  act(() => mockOptions.edit?.onError())
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Failed to edit invite link',
    {type: 'error'},
  ])
  await result.rerenderAsync(
    dialog({...enabled, joinRule: 'followedByOwner', requireApproval: true}),
  )
  expect(result.getByLabelText('Edit link settings')).toBeTruthy()
  fireEvent.press(result.getByLabelText('Edit link settings'))
  fireEvent.press(result.getByLabelText('select anyone'))
  act(() => mockDialogProps.mock.lastCall?.[0].onClose())
  fireEvent.press(result.getByLabelText('Edit link settings'))
  expect(result.getByLabelText('Back')).toBeTruthy()
})

test('owner/nonowner invite policy, disable, re-enable, deferred post and share ordering', async () => {
  const result = await renderAsync(dialog(enabled))
  fireEvent.press(result.getByLabelText('Post link'))
  expect(mockEvents).toEqual([
    [
      'metric',
      'groupchat:inviteLink:shareButton:press',
      {convoId: 'g', method: 'post'},
    ],
    ['close'],
  ])
  mockCloseCallback.mock.lastCall?.[0]?.()
  expect(mockEvents.at(-1)).toEqual([
    'composer',
    {text: 'https://bsky.app/chat/AbC1234', logContext: 'Other'},
  ])
  fireEvent.press(result.getByLabelText('Share'))
  expect(mockEvents.slice(-2)).toEqual([
    [
      'metric',
      'groupchat:inviteLink:shareButton:press',
      {convoId: 'g', method: 'native'},
    ],
    ['share', 'https://bsky.app/chat/AbC1234'],
  ])
  fireEvent.press(result.getByLabelText('Disable'))
  fireEvent.press(result.getByLabelText('Cancel'))
  fireEvent.press(result.getByLabelText('Disable'))
  fireEvent.press(result.getByLabelText('Disable link'))
  expect(mockEvents.at(-1)).toEqual(['disable', 'g'])
  act(() => mockOptions.disable?.onSuccess?.())
  expect(mockEvents.at(-1)).toEqual([
    'metric',
    'groupchat:owner:inviteLink:disable',
    {convoId: 'g'},
  ])
  const disabled = {...enabled, enabledStatus: 'disabled'} as const
  await result.rerenderAsync(dialog(disabled))
  fireEvent.press(result.getByLabelText('Re-enable invite link'))
  expect(mockEvents.at(-1)).toEqual(['enable', 'g'])
  await result.rerenderAsync(dialog(enabled, false))
  expect(result.queryByLabelText('Edit link settings')).toBeNull()
  expect(result.queryByLabelText('Disable')).toBeNull()
  await result.rerenderAsync(dialog(disabled, false))
  expect(
    result.getByText('There is no invite link for this group chat.'),
  ).toBeTruthy()
  fireEvent.press(result.getByLabelText('Close'))
  expect(mockEvents.at(-1)).toEqual(['close'])
})

test('copy and edit preserve callback identity, rest props, animation timers and render props', async () => {
  jest.useFakeTimers()
  const press = jest.fn((event: unknown) => mockEvents.push(['press', event]))
  const evt = {nativeEvent: {tag: 1}}
  const renderChild = jest.fn((_context: unknown) => <MockText>child</MockText>)
  const result = await renderAsync(
    wrap(
      <CopyTextButton
        label="copy"
        value="hello"
        color="primary"
        onPress={press}>
        {renderChild}
      </CopyTextButton>,
    ),
  )
  expect(renderChild).toHaveBeenLastCalledWith(mockContext)
  expect(mockButton.mock.lastCall?.[0]).toMatchObject({
    color: 'primary',
    label: 'copy',
  })
  fireEvent.press(result.getByLabelText('copy'), evt)
  expect(mockEvents).toEqual([
    ['copy', 'hello'],
    ['press', evt],
  ])
  expect(result.getByText('Copied!')).toBeTruthy()
  expect(mockAnimation.duration).toHaveBeenCalledWith(100)
  expect(mockAnimation.duration).toHaveBeenCalledWith(2000)
  act(() => jest.advanceTimersByTime(99))
  expect(result.getByText('Copied!')).toBeTruthy()
  act(() => jest.advanceTimersByTime(1))
  expect(result.queryByText('Copied!')).toBeNull()
  await result.rerenderAsync(
    wrap(
      <EditTextButton label="edit" value="preserved" onPress={press}>
        {renderChild}
      </EditTextButton>,
    ),
  )
  expect(mockButton.mock.lastCall?.[0]).toMatchObject({
    value: 'preserved',
    onPress: press,
  })
  expect(result.getByText('Edit')).toBeTruthy()
  fireEvent.press(result.getByLabelText('edit'), evt)
  expect(mockEvents.at(-1)).toEqual(['press', evt])
})

test('reduced-motion copy stays visible for two seconds and removes timers on unmount', async () => {
  jest.useFakeTimers()
  mockReduced = true
  const result = await renderAsync(
    wrap(
      <CopyTextButton label="copy reduced" value="hello">
        <MockText>text</MockText>
      </CopyTextButton>,
    ),
  )
  fireEvent.press(result.getByLabelText('copy reduced'))
  expect(result.getByText('Copied!')).toBeTruthy()
  act(() => jest.advanceTimersByTime(1999))
  expect(result.getByText('Copied!')).toBeTruthy()
  act(() => jest.advanceTimersByTime(1))
  expect(result.queryByText('Copied!')).toBeNull()
  fireEvent.press(result.getByLabelText('copy reduced'))
  const cleanup = jest.spyOn(globalThis, 'clearTimeout')
  await result.unmountAsync()
  expect(cleanup).toHaveBeenCalled()
  cleanup.mockRestore()
})

test('existing locale catalogs format the same invite plural and creation date', async () => {
  i18n.activate('de')
  globalI18n.activate('de')
  const translated = i18n._.bind(i18n)
  const result = await renderAsync(dialog())
  expect(result.getByText(translated('4eCzuk', {'0': 10}))).toBeTruthy()
  await result.rerenderAsync(dialog(enabled))
  expect(result.getByText(translated('MXSt4t', {'0': date}))).toBeTruthy()
})
