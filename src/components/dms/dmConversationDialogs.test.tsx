import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {moderateProfile, type ModerationOpts} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {type app, chat} from '#/lexicons'
import {BlockedByListDialog} from './BlockedByListDialog'
import {LeaveConvoPrompt} from './LeaveConvoPrompt'
import {MessageProfileButton} from './MessageProfileButton'
import {MessagesListBlockedFooter} from './MessagesListBlockedFooter'

const mockLeave = jest.fn()
const mockUnblock = jest.fn()
const mockInitiate = jest.fn()
const mockNavigate = jest.fn()
const mockDispatch = jest.fn()
const mockToast = jest.fn()
const mockMetric = jest.fn()
const mockVerify = jest.fn(
  (callback: () => void, _config: {instructions: React.ReactNode[]}) =>
    callback,
)
const mockLeaveOptions = jest.fn(
  (
    _id: string,
    _options: {onMutate: () => void; onError: (error: Error) => void},
  ) => {},
)
const mockInitiateOptions = jest.fn(
  (_options: {
    onSuccess: (data: {convo: {id: string}}) => void
    onError: () => void
  }) => {},
)
const mockNavigation = {
  getState: () => ({routeNames: ['Messages']}),
  dispatch: (action: unknown) => mockDispatch(action),
  navigate: (screen: string, params: unknown) => mockNavigate(screen, params),
}
const mockNavigationAction = jest.fn(
  (_params: unknown, _state: unknown, _mode: string) => ({
    type: 'REPLACE',
    payload: {name: 'Messages'},
  }),
)
const mockTheme = {
  atoms: {
    text: {color: '#000'},
    text_contrast_high: {color: '#111'},
    bg_contrast_25: {backgroundColor: '#ccc'},
    bg_contrast_50: {backgroundColor: '#bbb'},
  },
}
const mockControls: DialogControlProps[] = []
let mockAvailability: {canChat: boolean; convo?: {id: string}} | undefined
const mockMakeControl = (): DialogControlProps => ({
  id: 'control',
  ref: {current: null},
  open: jest.fn(),
  close: jest.fn(),
})
jest.mock('#/alf', () => ({
  atoms: {},
  platform: ({default: value}: {default: string}) => value,
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (event: string, payload: unknown) => mockMetric(event, payload),
  }),
}))
jest.mock('#/env', () => ({IS_INTERNAL: false}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (icon: unknown) => icon,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const control = mockMakeControl()
    mockControls.push(control)
    return control
  },
  Close: () => null,
}))
jest.mock('#/components/Prompt', () => ({
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  TitleText: MockText,
  Actions: MockView,
  Action: ({cta, onPress}: {cta: string; onPress: () => void}) => (
    <MockPressable
      accessibilityLabel={cta}
      accessibilityHint=""
      onPress={onPress}
    />
  ),
  Basic: ({
    title,
    description,
    confirmButtonCta,
    onConfirm,
  }: {
    title: string
    description: string
    confirmButtonCta: string
    onConfirm: () => void
  }) => (
    <MockView>
      <MockText>{title}</MockText>
      <MockText>{description}</MockText>
      <MockPressable
        accessibilityLabel={confirmButtonCta}
        accessibilityHint=""
        onPress={onConfirm}
      />
    </MockView>
  ),
}))
const mockLinks = jest.fn((_props: {to: string; label: string}) => {})
jest.mock('#/components/Link', () => ({
  InlineLinkText: (p: PropsWithChildren<{to: string; label: string}>) => {
    mockLinks(p)
    return <MockText>{p.children}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    testID,
    children,
  }: PropsWithChildren<{
    label: string
    onPress: () => void
    testID?: string
  }>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      testID={testID}
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonIcon: () => null,
  ButtonText: MockText,
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/navigation', () => ({
  getMessagesNavigationAction: (
    ...args: Parameters<typeof mockNavigationAction>
  ) => mockNavigationAction(...args),
}))
jest.mock('#/state/queries/messages/leave-conversation', () => ({
  useLeaveConvo: (...args: Parameters<typeof mockLeaveOptions>) => {
    mockLeaveOptions(...args)
    return {mutate: mockLeave}
  },
}))
jest.mock('#/state/cache/profile-shadow', () => ({
  useProfileShadow: (x: unknown) => x,
}))
jest.mock('#/state/queries/profile', () => ({
  useProfileBlockMutationQueue: () => [jest.fn(), mockUnblock],
}))
jest.mock('#/lib/hooks/useRequireEmailVerification', () => ({
  useRequireEmailVerification: () => mockVerify,
}))
jest.mock('#/state/queries/messages/get-convo-availability', () => ({
  useGetConvoAvailabilityQuery: () => ({data: mockAvailability}),
}))
jest.mock('#/state/queries/messages/get-convo-for-members', () => ({
  useGetConvoForMembers: (...args: Parameters<typeof mockInitiateOptions>) => {
    mockInitiateOptions(...args)
    return {mutate: mockInitiate}
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en}})
const wrap = (element: React.ReactElement) => (
  <I18nProvider i18n={i18n}>{element}</I18nProvider>
)
const moderationOpts: ModerationOpts = {
  userDid: 'did:plc:owner',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const profile: app.bsky.actor.defs.ProfileViewDetailed = {
  did: 'did:plc:actor',
  handle: 'actor.test',
  associated: {chat: {allowIncoming: 'all'}},
}
const list: app.bsky.graph.defs.ListViewBasic = {
  uri: 'at://did:plc:owner/app.bsky.graph.list/abc',
  cid: 'bafyreicl6ujc6ncfktctxxroxognfn7d2fqavvrryoc2lv6m4i6hpbkfti',
  name: 'My moderation list',
  purpose: 'app.bsky.graph.defs#modlist',
}
beforeEach(() => {
  jest.clearAllMocks()
  mockControls.length = 0
  mockAvailability = undefined
})
it('lists actual SDK list blocks and opens the corresponding list', async () => {
  const blocked = moderateProfile(
    {
      ...profile,
      viewer: {
        blockingByList: list,
        blocking: 'at://did:plc:owner/app.bsky.graph.block/abc' as const,
      },
    },
    moderationOpts,
  ).ui('profileView').alerts
  expect(blocked.some(cause => cause.source.type === 'list')).toBe(true)
  const r = await renderAsync(
    wrap(
      <BlockedByListDialog control={mockMakeControl()} listBlocks={blocked} />,
    ),
  )
  expect(r.getByText('User blocked by list')).toBeTruthy()
  expect(mockLinks).toHaveBeenCalledWith(
    expect.objectContaining({
      label: list.name,
      to: '/profile/did:plc:owner/lists/abc',
    }),
  )
  await r.unmountAsync()
})
it('uses the original leave prompt, exact mutation and method-specific error classification', async () => {
  const control = mockMakeControl()
  const r = await renderAsync(
    wrap(
      <LeaveConvoPrompt
        control={control}
        convoId="c"
        currentScreen="conversation"
      />,
    ),
  )
  expect(r.getByText(/Your messages will be deleted for you/)).toBeTruthy()
  fireEvent.press(r.getByLabelText('Leave'))
  expect(mockLeave).toHaveBeenCalledTimes(1)
  const [id, options] = mockLeaveOptions.mock.calls.at(-1)!
  expect(id).toBe('c')
  act(() => options.onMutate())
  expect(mockNavigationAction).toHaveBeenCalledWith(
    {animation: 'pop'},
    {routeNames: ['Messages']},
    'replace',
  )
  expect(mockDispatch).toHaveBeenCalledWith({
    type: 'REPLACE',
    payload: {name: 'Messages'},
  })
  const method = getMain(chat.bsky.convo.leaveConvo)
  for (const [code, expected] of [
    ['InvalidConvo', 'Conversation not found.'],
    ['OwnerCannotLeave', 'Owner must lock the group before leaving.'],
    ['BlockedActor', 'Could not leave chat'],
  ]) {
    act(() =>
      options.onError(
        new XrpcResponseError(
          method,
          new Response(JSON.stringify({error: code}), {status: 400}),
          {encoding: 'application/json', body: {error: code}},
        ),
      ),
    )
    expect(mockToast).toHaveBeenLastCalledWith(expected, {type: 'error'})
  }
  act(() => options.onError(new Error('Network request failed')))
  expect(mockToast).toHaveBeenLastCalledWith(
    'A network error occurred. Please check your internet connection.',
    {type: 'error'},
  )
  await r.rerenderAsync(
    wrap(
      <LeaveConvoPrompt
        control={control}
        convoId="c"
        currentScreen="list"
        hasMessages={false}
      />,
    ),
  )
  expect(
    r.getByText('Are you sure you want to leave this conversation?'),
  ).toBeTruthy()
  mockDispatch.mockClear()
  act(() => mockLeaveOptions.mock.calls.at(-1)![1].onMutate())
  expect(mockDispatch).not.toHaveBeenCalled()
  await r.unmountAsync()
})
it('uses a list dialog for moderation-list blocks and the raw unblock queue for user blocks', async () => {
  for (const viewer of [
    {
      blockingByList: list,
      blocking: 'at://did:plc:owner/app.bsky.graph.block/abc' as const,
    },
    {blocking: 'at://did:plc:owner/app.bsky.graph.block/abc' as const},
    {blockedBy: true},
  ]) {
    mockControls.length = 0
    mockUnblock.mockClear()
    const moderation = moderateProfile({...profile, viewer}, moderationOpts)
    const r = await renderAsync(
      wrap(
        <MessagesListBlockedFooter
          recipient={profile}
          convoId="c"
          moderation={moderation}
          isGroup={false}
        />,
      ),
    )
    if ('blockedBy' in viewer) {
      expect(r.getByText('This person is blocking you')).toBeTruthy()
      expect(r.queryByLabelText('Unblock')).toBeNull()
    } else {
      expect(r.getByText('You are blocking this person')).toBeTruthy()
      fireEvent.press(r.getByLabelText('Unblock'))
      if ('blockingByList' in viewer) {
        expect(mockControls[1].open).toHaveBeenCalledTimes(1)
        expect(mockUnblock).not.toHaveBeenCalled()
      } else {
        expect(mockUnblock).toHaveBeenCalledTimes(1)
      }
    }
    fireEvent.press(r.getByLabelText('Leave chat'))
    expect(mockControls[0].open).toHaveBeenCalledTimes(1)
    await r.unmountAsync()
  }
})
it('preserves profile button pending, existing and new conversations with email verification', async () => {
  const r = await renderAsync(wrap(<MessageProfileButton profile={profile} />))
  expect(
    r.getByTestId('dmBtnLoading', {includeHiddenElements: true}),
  ).toBeTruthy()
  expect(mockVerify.mock.calls[0][1].instructions[0]).toMatchObject({
    key: 'message',
  })
  mockAvailability = {canChat: true, convo: {id: 'existing'}}
  await r.rerenderAsync(wrap(<MessageProfileButton profile={profile} />))
  fireEvent.press(r.getByLabelText('Message actor.test'))
  expect(mockMetric).toHaveBeenLastCalledWith('chat:open', {
    logContext: 'ProfileHeader',
  })
  expect(mockNavigate).toHaveBeenLastCalledWith('MessagesConversation', {
    conversation: 'existing',
  })
  expect(mockInitiate).not.toHaveBeenCalled()
  mockAvailability = {canChat: true}
  await r.rerenderAsync(wrap(<MessageProfileButton profile={profile} />))
  fireEvent.press(r.getByLabelText('Message actor.test'))
  expect(mockMetric).toHaveBeenLastCalledWith('chat:create', {
    logContext: 'ProfileHeader',
  })
  expect(mockInitiate).toHaveBeenCalledWith([profile.did])
  const options = mockInitiateOptions.mock.calls.at(-1)![0]
  act(() => options.onSuccess({convo: {id: 'new'}}))
  expect(mockNavigate).toHaveBeenLastCalledWith('MessagesConversation', {
    conversation: 'new',
  })
  act(() => options.onError())
  expect(mockToast).toHaveBeenLastCalledWith('Failed to create conversation')
  mockAvailability = {canChat: false}
  await r.rerenderAsync(wrap(<MessageProfileButton profile={profile} />))
  expect(r.queryByTestId('dmBtn')).toBeNull()
  await r.unmountAsync()
})
