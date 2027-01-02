import {type PropsWithChildren, useRef as mockUseRef} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {RichText as SdkRichText} from '@bsky/sdk/richtext'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {sanitizeHandle} from '#/lib/strings/handles'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ConvoItem} from '#/state/messages/convo/ConvoStateTypes'
import {type chat} from '#/lexicons'
import {
  MessageItem,
  MessageItemMetadata,
  type MessageItemNeighbor,
} from './MessageItem'

type Profile = chat.bsky.actor.defs.ProfileViewBasic
const date = '2026-01-01T12:00:00Z' as const
const alice: Profile = {
  did: 'did:plc:alice',
  handle: 'alice.test',
  displayName: 'Alice',
}
const bob: Profile = {
  did: 'did:plc:bob',
  handle: 'bob.test',
  displayName: 'Bob',
}
const mockOpts: ModerationOpts = {
  userDid: alice.did,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const mockProfiles = new Map([
  [alice.did, alice],
  [bob.did, bob],
])
const mockTheme = {
  atoms: {
    text: {color: '#000'},
    text_contrast_high: {color: '#333'},
    text_contrast_medium: {color: '#777'},
    bg: {backgroundColor: '#fff'},
    bg_contrast_25: {backgroundColor: '#ccc'},
    border_contrast_low: {borderColor: '#bbb'},
    border_contrast_high: {borderColor: '#aaa'},
    shadow_xs: {},
  },
  palette: {
    primary_100: '#111',
    primary_300: '#333',
    primary_500: '#555',
    primary_900: '#999',
    contrast_50: '#aaa',
    negative_400: '#900',
    white: '#fff',
  },
}
const mockTiming = jest.fn((n: number, _options: {duration: number}) => n)
const mockSequence = jest.fn((...n: number[]) => n.at(-1)!)
const mockDelay = jest.fn((_delay: number, n: number) => n)
const mockInterpolate = jest.fn(
  (n: number, _bounds: number[], colors: string[]) => colors[n ? 1 : 0],
)
const mockSharedSets = jest.fn((_initial: number, _value: number) => {})
const mockStyles = jest.fn((_callback: () => unknown) => {})
const mockAnimatedView = jest.fn(
  (
    _props: PropsWithChildren<{
      style?: unknown
      accessibilityHint?: string
      entering?: unknown
      exiting?: unknown
    }>,
  ) => {},
)
const mockOpenReactions = jest.fn((_message: unknown) => {})
const mockScrollTo = jest.fn()
let mockHighlighted: {id: string; key: number} | null = null
const mockQuery = {}
const mockCache = jest.fn()
const mockUnblock = jest.fn(() => Promise.resolve())
const mockOpen = jest.fn()
const mockContextMenu = jest.fn(
  (
    _props: PropsWithChildren<{
      message: unknown
      senderProfile: unknown
      isFromSelf: boolean
    }>,
  ) => {},
)
const mockAvatar = jest.fn((_props: unknown) => {})
const mockEmbed = jest.fn(
  (_props: {
    embed: unknown
    squaredTopCorner: boolean
    squaredBottomCorner: boolean
  }) => {},
)
const mockInvite = jest.fn(
  (_props: {
    embed: unknown
    squaredTopCorner: boolean
    squaredBottomCorner: boolean
  }) => {},
)
const mockRich = jest.fn((_props: {value: SdkRichText; style: unknown}) => {})
const mockRetry = jest.fn(
  (_props: {onPress: (event: {preventDefault: () => void}) => unknown}) => {},
)
const mockPrompt = jest.fn((_props: {cta: string; onPress: () => void}) => {})
let mockPlatform: 'android' | 'ios' | 'web' = 'ios'
const mockBuilder = (name: string) => ({
  springify: (n: number) => ({
    delay: (delay: number) => ({name, springify: n, delay}),
  }),
  delay: (delay: number) => ({name, delay}),
})
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (
      props: PropsWithChildren<{
        style?: unknown
        accessibilityHint?: string
        entering?: unknown
        exiting?: unknown
      }>,
    ) => {
      mockAnimatedView(props)
      return <MockView>{props.children}</MockView>
    },
  },
  useSharedValue: (initial: number) => {
    const ref = mockUseRef<{
      get: () => number
      set: (value: number) => void
    } | null>(null)
    if (ref.current === null) {
      let value = initial
      ref.current = {
        get: () => value,
        set: n => {
          mockSharedSets(initial, n)
          value = n
        },
      }
    }
    return ref.current
  },
  useAnimatedStyle: (callback: () => unknown) => {
    mockStyles(callback)
    return callback()
  },
  withTiming: (...args: Parameters<typeof mockTiming>) => mockTiming(...args),
  withSequence: (...args: number[]) => mockSequence(...args),
  withDelay: (...args: Parameters<typeof mockDelay>) => mockDelay(...args),
  interpolateColor: (...args: Parameters<typeof mockInterpolate>) =>
    mockInterpolate(...args),
  FadeIn: mockBuilder('in'),
  FadeOut: mockBuilder('out'),
  ZoomIn: mockBuilder('zoomIn'),
  ZoomOut: mockBuilder('zoomOut'),
  LinearTransition: mockBuilder('layout'),
  LayoutAnimationConfig: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
}))
jest.mock('#/alf', () => ({
  atoms: {mt_2xs: {marginTop: 2}, mb_sm: {marginBottom: 8}},
  useTheme: () => mockTheme,
  native: (value: unknown) => (mockPlatform === 'web' ? undefined : value),
  platform: (values: Record<string, unknown>) =>
    values[mockPlatform] ?? values.default,
  tokens: {space: {sm: 8}},
  utils: {alpha: (color: string, _opacity: number) => color},
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockPlatform === 'web'
  },
  get IS_NATIVE() {
    return mockPlatform !== 'web'
  },
  IS_INTERNAL: false,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: alice}),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useMaybeProfileShadow: (profile: unknown) => profile,
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/state/messages/convo/convoProvider', () => ({
  useConvoActive: () => ({}),
}))
jest.mock('#/state/queries/profile', () => ({
  useProfileBlockMutationQueue: () => [jest.fn(), mockUnblock],
}))
jest.mock('#/state/queries/unstableProfileCache', () => ({
  unstableCacheProfileView: (...args: unknown[]) => mockCache(...args),
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('#/components/Toast', () => ({show: jest.fn()}))
jest.mock('#/components/dms/ActionsWrapper', () => ({
  ActionsWrapper: (
    props: PropsWithChildren<{
      message: unknown
      senderProfile: unknown
      isFromSelf: boolean
    }>,
  ) => {
    mockContextMenu(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('#/components/dms/MessageOverlays', () => ({
  useMessageDialogs: () => ({openReactions: mockOpenReactions}),
}))
jest.mock('#/components/dms/MessageReplies', () => ({
  useMessageReplies: () => ({
    scrollToMessage: mockScrollTo,
    highlightedMessage: mockHighlighted,
  }),
}))
jest.mock('#/components/dms/DateDivider', () => ({
  DateDivider: ({date}: {date: string}) => <MockText>{date}</MockText>,
}))
jest.mock('#/components/dms/MessageItemEmbed', () => ({
  MessageItemEmbed: (props: {
    embed: unknown
    squaredTopCorner: boolean
    squaredBottomCorner: boolean
  }) => {
    mockEmbed(props)
    return <MockText>embed</MockText>
  },
}))
jest.mock('#/components/dms/MessageItemInviteEmbed', () => ({
  MessageItemInviteEmbed: (props: {
    embed: unknown
    squaredTopCorner: boolean
    squaredBottomCorner: boolean
  }) => {
    mockInvite(props)
    return <MockText>invite</MockText>
  },
}))
jest.mock('#/components/ProfileCardMain', () => ({
  AvatarPlaceholder: () => null,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  PreviewableUserAvatar: (props: unknown) => {
    mockAvatar(props)
    return null
  },
  UserAvatar: () => null,
}))
jest.mock('#/view/com/pager/DraggableScrollView', () => ({
  DraggableScrollView: MockView,
}))
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => ({
  Outer: MockView,
  ScrollableInner: MockView,
  Close: () => null,
  Handle: () => null,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/RichText', () => ({
  RichText: (props: {value: SdkRichText; style: unknown}) => {
    mockRich(props)
    return <MockText>{props.value.text}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
    disabled,
  }: PropsWithChildren<{
    label: string
    onPress?: () => void
    disabled?: boolean
  }>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      disabled={disabled}
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
}))
jest.mock('#/components/Link', () => ({
  InlineLinkText: (
    props: PropsWithChildren<{
      onPress: (event: {preventDefault: () => void}) => unknown
    }>,
  ) => {
    mockRetry(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => ({open: mockOpen}),
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Content: MockView,
  TitleText: MockText,
  DescriptionText: MockText,
  Actions: MockView,
  Action: (props: {cta: string; onPress: () => void}) => {
    mockPrompt(props)
    return (
      <MockPressable
        accessibilityLabel={props.cta}
        accessibilityHint=""
        onPress={props.onPress}
      />
    )
  },
}))
const local = setupI18n({locale: 'en', messages: {en, de}})
type Message = chat.bsky.convo.defs.MessageView & {
  $type: 'chat.bsky.convo.defs#messageView'
}
const msg = (
  id: string,
  text = 'Hello',
  sentAt: Message['sentAt'] = date,
  from: Profile = bob,
): Message => ({
  $type: 'chat.bsky.convo.defs#messageView',
  id,
  rev: 'r',
  text,
  sender: {did: from.did},
  sentAt,
})
const item = (message: Message): ConvoItem & {type: 'message'} => ({
  type: 'message',
  key: message.id,
  message,
})
const wrap = (
  message: Message,
  prev: MessageItemNeighbor = null,
  next: MessageItemNeighbor = null,
  profiles: Map<string, Profile> = mockProfiles,
  isGroupChat = true,
) => (
  <I18nProvider i18n={local}>
    <MessageItem
      item={item(message)}
      isGroupChat={isGroupChat}
      prevMessage={prev}
      nextMessage={next}
      relatedProfiles={profiles}
    />
  </I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockHighlighted = null
  mockPlatform = 'ios'
  local.activate('en')
  globalI18n.load('en', en)
  globalI18n.activate('en')
})

it('preserves actual rich text, message identity, cluster radii, emoji bypass and highlight animation', async () => {
  const message = msg('m')
  const previous = msg('prev', 'Previous', '2026-01-01T11:59:00Z')
  const next = msg('next', 'Next', '2026-01-01T12:01:00Z')
  const r = await renderAsync(wrap(message, previous, next))
  expect(r.getByText('Hello')).toBeTruthy()
  expect(r.queryByText(date)).toBeNull()
  expect(mockContextMenu.mock.calls.at(-1)![0].message).toBe(message)
  expect(mockContextMenu.mock.calls.at(-1)![0].senderProfile).toBe(bob)
  expect(mockContextMenu.mock.calls.at(-1)![0].isFromSelf).toBe(false)
  expect(Array.isArray(mockContextMenu.mock.calls.at(-1)![0].children)).toBe(
    true,
  )
  expect(mockRich.mock.calls.at(-1)![0].value).toBeInstanceOf(SdkRichText)
  expect(mockStyles.mock.calls.at(-1)![0]()).toEqual({
    borderBottomLeftRadius: 4,
    borderTopLeftRadius: 4,
  })
  expect(mockTiming.mock.calls).toEqual([
    [4, {duration: 300}],
    [4, {duration: 300}],
  ])
  mockHighlighted = {id: 'm', key: 1}
  await r.rerenderAsync(wrap({...message}, previous, next))
  expect(mockTiming).toHaveBeenCalledWith(1, {duration: 150})
  expect(mockTiming).toHaveBeenCalledWith(0, {duration: 450})
  expect(mockDelay).toHaveBeenCalledWith(400, 0)
  expect(mockSequence).toHaveBeenCalledWith(1, 0)
  await r.unmountAsync()
  mockTiming.mockClear()
  const emoji = await renderAsync(wrap(msg('emoji', '❤️'), null, next))
  expect(emoji.getByText('❤️')).toBeTruthy()
  expect(mockTiming).not.toHaveBeenCalled()
  expect(mockSharedSets).toHaveBeenCalledWith(20, 20)
  await emoji.unmountAsync()
})
it('preserves reply captions, scroll target and privacy of blocked original message content', async () => {
  const source = msg('source', 'Quoted content', date, alice)
  const reply: Message = {...msg('reply'), replyTo: source}
  let r = await renderAsync(wrap(reply))
  expect(r.getByText('Bob replied to you')).toBeTruthy()
  expect(r.getByText('Quoted content')).toBeTruthy()
  fireEvent.press(r.getByLabelText('Scroll to the message this is replying to'))
  expect(mockScrollTo).toHaveBeenCalledWith(source.id)
  await r.unmountAsync()
  const profiles = new Map(mockProfiles)
  profiles.set(alice.did, {...alice, viewer: {blockedBy: true}})
  r = await renderAsync(wrap(reply, null, null, profiles))
  expect(r.queryByText('Quoted content')).toBeNull()
  expect(r.getByText('(blocked message hidden)')).toBeTruthy()
  await r.unmountAsync()
  const before: Message = {
    ...msg('before'),
    replyTo: {$type: 'chat.bsky.convo.defs#messageBeforeUserJoinedGroupView'},
  }
  r = await renderAsync(wrap(before))
  expect(r.getByText('Someone replied')).toBeTruthy()
  expect(r.getByText('(message sent before you joined)')).toBeTruthy()
  expect(
    r.getByLabelText('A reply to a message sent before you joined'),
  ).toBeDisabled()
  await r.unmountAsync()
})
it('preserves reaction label, filtering and raw message callback, and failed-send retry receiver', async () => {
  const message: Message = {
    ...msg('reacted'),
    reactions: [
      {value: '❤️', createdAt: date, sender: {did: alice.did}},
      {value: '❤️', createdAt: date, sender: {did: bob.did}},
    ],
  }
  const r = await renderAsync(wrap(message))
  const button = r.getByLabelText('2 people reacted – ❤️')
  expect(button).toBeTruthy()
  fireEvent.press(button)
  expect(mockOpenReactions).toHaveBeenCalledWith(message)
  expect(mockOpenReactions.mock.calls[0][0]).toBe(message)
  await r.unmountAsync()
  const blocked = new Map(mockProfiles)
  blocked.set(bob.did, {
    ...bob,
    viewer: {blocking: 'at://did:plc:alice/app.bsky.graph.block/b'},
  })
  const hidden = await renderAsync(wrap(message, null, null, blocked))
  expect(hidden.queryByText('Hello')).toBeNull()
  expect(
    hidden.getByText(
      'This message is hidden because you are blocking this user.',
    ),
  ).toBeTruthy()
  fireEvent.press(
    hidden.getByLabelText(
      'This message is hidden because you are blocking this user.',
    ),
  )
  expect(mockOpen).toHaveBeenCalled()
  fireEvent.press(hidden.getByLabelText('Unblock'))
  expect(mockUnblock).toHaveBeenCalled()
  await hidden.unmountAsync()
  const retry = jest.fn()
  const pending: ConvoItem & {type: 'pending-message'} = {
    type: 'pending-message',
    key: 'pending',
    message: msg('pending'),
    failed: true,
    retry,
  }
  const metadata = await renderAsync(
    <I18nProvider i18n={local}>
      <MessageItemMetadata item={pending} style={[]} />
    </I18nProvider>,
  )
  expect(metadata.getByText('Message failed to send.')).toBeTruthy()
  const event = {preventDefault: jest.fn()}
  act(() => {
    expect(mockRetry.mock.calls.at(-1)![0].onPress(event)).toBe(false)
  })
  expect(event.preventDefault).toHaveBeenCalled()
  expect(retry).toHaveBeenCalled()
  expect(retry.mock.contexts[0]).toBe(pending)
  await metadata.unmountAsync()
})
it('preserves translated computed reaction, plural and blocked-prompt placeholders in both locales', async () => {
  const expectedTranslation = local._.bind(local)
  const isolated = msg('other')
  const one: Message = {
    ...isolated,
    reactions: [{value: '❤️', createdAt: date, sender: {did: bob.did}}],
  }
  const two: Message = {
    ...one,
    reactions: [
      ...one.reactions!,
      {value: '❤️', createdAt: date, sender: {did: alice.did}},
    ],
  }
  for (const locale of ['en', 'de']) {
    local.activate(locale)
    globalI18n.load('de', de)
    globalI18n.activate(locale)
    let r = await renderAsync(wrap(one))
    expect(
      r.getByLabelText(expectedTranslation('lgGy4I', {'0': 'Bob', '1': '❤️'})),
    ).toBeTruthy()
    await r.unmountAsync()
    r = await renderAsync(wrap(two))
    expect(
      r.getByLabelText(expectedTranslation('VUt6eq', {'0': 2, '1': '❤️'})),
    ).toBeTruthy()
    await r.unmountAsync()
    for (const viewer of [
      {blocking: 'at://did:plc:alice/app.bsky.graph.block/b' as const},
      {blockedBy: true},
    ]) {
      const profiles = new Map(mockProfiles)
      profiles.set(bob.did, {...bob, viewer})
      r = await renderAsync(wrap(isolated, null, null, profiles))
      expect(
        r.getByText(
          expectedTranslation('blocking' in viewer ? 'b3OHCJ' : 'VSub2I', {
            '0': sanitizeHandle(bob.handle, '@'),
          }),
        ),
      ).toBeTruthy()
      await r.unmountAsync()
    }
  }
})
it('passes exact record or invite embed identity, coupled text radius and deleted reply target', async () => {
  const record: NonNullable<Message['embed']> = {
    $type: 'app.bsky.embed.record#view',
    record: {
      $type: 'app.bsky.embed.record#viewNotFound',
      uri: 'at://did:plc:bob/app.bsky.feed.post/abc',
      notFound: true,
    },
  }
  const withEmbed: Message = {...msg('record'), embed: record}
  let r = await renderAsync(wrap(withEmbed))
  expect(mockEmbed.mock.calls.at(-1)![0].embed).toBe(record)
  expect(mockEmbed.mock.calls.at(-1)![0]).toMatchObject({
    squaredBottomCorner: true,
    squaredTopCorner: false,
  })
  expect(mockStyles.mock.calls.at(-1)![0]()).toMatchObject({
    borderTopLeftRadius: 4,
  })
  await r.unmountAsync()
  const invite: NonNullable<Message['embed']> = {
    $type: 'chat.bsky.embed.joinLink#view',
    joinLinkPreview: {
      $type: 'chat.bsky.group.defs#joinLinkPreviewView',
      code: 'abcdefgh',
      name: 'Group',
      owner: alice,
      convoId: 'c',
      joinRule: 'anyone',
      memberCount: 2,
      memberLimit: 10,
      requireApproval: false,
    },
  }
  r = await renderAsync(wrap({...msg('invite'), embed: invite}))
  expect(mockInvite.mock.calls.at(-1)![0].embed).toBe(invite)
  expect(mockInvite.mock.calls.at(-1)![0]).toMatchObject({
    squaredBottomCorner: true,
    squaredTopCorner: false,
  })
  await r.unmountAsync()
  const dead: chat.bsky.convo.defs.DeletedMessageView & {
    $type: 'chat.bsky.convo.defs#deletedMessageView'
  } = {
    $type: 'chat.bsky.convo.defs#deletedMessageView',
    id: 'dead',
    rev: 'r',
    sender: {did: alice.did},
    sentAt: date,
  }
  r = await renderAsync(wrap({...msg('reply'), replyTo: dead}))
  expect(r.getByText('(deleted message)')).toBeTruthy()
  fireEvent.press(r.getByLabelText('Scroll to the message this is replying to'))
  expect(mockScrollTo).toHaveBeenLastCalledWith(dead.id)
  await r.unmountAsync()
})
