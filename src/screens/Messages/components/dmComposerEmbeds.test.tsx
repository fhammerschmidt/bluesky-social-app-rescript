import {
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
} from 'react'
import {
  LayoutAnimation,
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {RichText as SdkRichText} from '@bsky/sdk/richtext'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEvent,
  renderAsync,
  renderHook,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app, type chat} from '#/lexicons'
import {
  MessageInputEmbed,
  useExtractEmbedFromFacets,
  useMessageEmbed,
} from './MessageInputEmbed'
import {MessageInputReply} from './MessageInputReply'

const author: app.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:alice',
  handle: 'alice.test',
  displayName: 'Alice',
}
const date = '2026-01-01T00:00:00.000Z'
const uri = 'at://did:plc:alice/app.bsky.feed.post/abc'
const postLink = 'https://bsky.app/profile/alice.test/post/abc'
const otherPostLink = 'https://bsky.app/profile/bob.test/post/def'
const inviteLink = 'https://bsky.app/chat/AbC1234'
const mockPost: app.bsky.feed.defs.PostView = {
  uri,
  cid: 'bafyabc',
  author,
  record: {$type: 'app.bsky.feed.post', text: 'Post content', createdAt: date},
  indexedAt: date,
}
const mockOpts: ModerationOpts = {
  userDid: 'did:plc:bob',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let mockModeration: ModerationOpts | undefined = mockOpts
let mockQuery: {status: string; data?: app.bsky.feed.defs.PostView} = {
  status: 'pending',
}
let mockInviteStatus = 'loading'
let mockRoute: {
  params: {embed?: string; embedSource?: 'recentChat' | 'chatSearch'}
} = {params: {}}
const mockEvents: unknown[] = []
const mockNavigation = {
  setParams: (params: typeof mockRoute.params) => {
    mockEvents.push(['params', params])
    mockRoute = {params}
  },
}
const mockMeta = jest.fn((_props: unknown) => {})
const mockAlerts = jest.fn((_props: {post: app.bsky.feed.defs.PostView}) => {})
const mockRich = jest.fn((_props: {value: SdkRichText}) => {})
const mockMedia = jest.fn((_props: unknown) => {})
const mockMakeLink = jest.fn(
  (_author: unknown, _kind: string, _key: string) => '/post-link',
)
const mockProfiles = new Map([[author.did, author]])
const mockMessage: chat.bsky.convo.defs.MessageView = {
  $type: 'chat.bsky.convo.defs#messageView',
  id: 'm',
  rev: 'r',
  text: 'Reply content',
  sender: {did: author.did},
  sentAt: date,
}
let mockReply: typeof mockMessage | null = mockMessage
const mockClearReply = () => mockEvents.push(['clear'])
const mockInputsContext = createContext<{
  query: typeof mockQuery
  moderation: ModerationOpts | undefined
  inviteStatus: string
  reply: typeof mockMessage | null
}>({
  query: mockQuery,
  moderation: mockModeration,
  inviteStatus: mockInviteStatus,
  reply: mockReply,
})
const mockTheme = {
  atoms: {
    text_contrast_high: {color: '#111'},
    text_contrast_medium: {color: '#555'},
    border_contrast_high: {borderColor: '#777'},
  },
}

jest.mock('#/alf', () => ({
  atoms: {
    flex_1: {flex: 1},
    flex_row: {flexDirection: 'row'},
    italic: {fontStyle: 'italic'},
  },
  useTheme: () => mockTheme,
}))
jest.mock('@react-navigation/native', () => ({
  useRoute: () => mockRoute,
  useNavigation: () => mockNavigation,
}))
jest.mock('#/state/queries/PostQueries', () =>
  jest.requireMock<typeof import('#/state/queries/post')>(
    '#/state/queries/post',
  ),
)
jest.mock('#/state/queries/post', () => ({
  usePostQuery: () => mockUseContext(mockInputsContext).query,
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockUseContext(mockInputsContext).moderation,
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (...args: Parameters<typeof mockMakeLink>) =>
    mockMakeLink(...args),
}))
jest.mock('#/state/messages/convo/convoProvider', () => ({
  useConvoActive: () => ({relatedProfiles: mockProfiles}),
}))
jest.mock('#/components/dms/MessageReplies', () => ({
  useMessageReplies: () => ({
    replyTo: mockUseContext(mockInputsContext).reply,
    clearReply: mockClearReply,
  }),
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>loading post</MockText>,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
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
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/view/com/util/PostMeta', () => {
  const component = (props: unknown) => {
    mockMeta(props)
    return null
  }
  return {PostMeta: component, make: component}
})
jest.mock('#/components/moderation/ContentHider', () => ({
  ContentHider: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
}))
jest.mock('#/components/moderation/PostAlerts', () => ({
  PostAlerts: (props: {post: app.bsky.feed.defs.PostView}) => {
    mockAlerts(props)
    return null
  },
}))
jest.mock('#/components/RichText', () => ({
  RichText: (props: {value: SdkRichText}) => {
    mockRich(props)
    return <MockText>{props.value.text}</MockText>
  },
}))
jest.mock('#/components/MediaPreview', () => ({
  Embed: (props: unknown) => {
    mockMedia(props)
    return null
  },
}))
jest.mock('#/components/dms/ChatInvite', () => ({
  Root: ({
    children,
    code,
    hasFixedHeight,
  }: PropsWithChildren<{code: string; hasFixedHeight: boolean}>) => (
    <MockView>
      <MockText>{code + ':' + hasFixedHeight}</MockText>
      {children}
    </MockView>
  ),
  useChatInvite: () => ({
    status: mockUseContext(mockInputsContext).inviteStatus,
  }),
  Loading: () => <MockText>loading invite</MockText>,
  Unavailable: () => <MockText>unavailable invite</MockText>,
  Card: ({size}: {size: string}) => <MockText>{'invite ' + size}</MockText>,
}))
jest.mock('#/logger', () => ({logger: {warn: jest.fn()}}))

const local = setupI18n({locale: 'en', messages: {en, de}})
const wrap = (children: React.ReactNode) => (
  <I18nProvider i18n={local}>
    <mockInputsContext.Provider
      value={{
        query: mockQuery,
        moderation: mockModeration,
        inviteStatus: mockInviteStatus,
        reply: mockReply,
      }}>
      {children}
    </mockInputsContext.Provider>
  </I18nProvider>
)
const translation = local._.bind(local)
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockRoute = {params: {}}
  mockInviteStatus = 'loading'
  mockModeration = mockOpts
  mockQuery = {status: 'pending'}
  mockReply = mockMessage
  mockProfiles.set(author.did, author)
  local.activate('en')
  globalI18n.load('en', en)
  globalI18n.activate('en')
})
afterEach(() => jest.restoreAllMocks())

it('maintains route-priority, actual pasted URLs, optional keys and clear-before-state ordering', () => {
  mockRoute = {params: {embed: uri}}
  const {result, rerender} = renderHook(() => useMessageEmbed())
  expect(result.current.embed).toStrictEqual({
    type: 'post',
    uri,
    fromShareMenu: true,
    shareSource: undefined,
  })
  const callback = result.current.setEmbed
  rerender(undefined)
  expect(result.current.setEmbed).toBe(callback)
  act(() => callback(inviteLink))
  expect(result.current.embed).toStrictEqual({
    type: 'post',
    uri,
    fromShareMenu: true,
    shareSource: undefined,
  })
  mockRoute = {params: {embed: uri + '2', embedSource: 'chatSearch'}}
  rerender(undefined)
  expect(result.current.embed).toStrictEqual({
    type: 'post',
    uri,
    fromShareMenu: true,
    shareSource: undefined,
  })
  act(() => result.current.setEmbed(undefined))
  expect(mockEvents).toEqual([['params', {embed: '', embedSource: undefined}]])
  expect(result.current.embed).toBeUndefined()
  act(() => result.current.setEmbed(inviteLink))
  expect(result.current.embed).toStrictEqual({type: 'invite', code: 'AbC1234'})
  act(() => result.current.setEmbed('https://example.test/other'))
  expect(result.current.embed).toStrictEqual({type: 'invite', code: 'AbC1234'})
  act(() => result.current.setEmbed(postLink))
  expect(result.current.embed).toStrictEqual({
    type: 'post',
    uri: 'at://alice.test/app.bsky.feed.post/abc',
  })
  act(() => result.current.setEmbed(inviteLink))
  mockRoute = {params: {embed: uri, embedSource: 'recentChat'}}
  rerender(undefined)
  expect(result.current.embed).toStrictEqual({
    type: 'post',
    uri,
    fromShareMenu: true,
    shareSource: 'recentChat',
  })
})

it('extracts the last matching real SDK link facet and only triggers on changed effect dependencies', () => {
  const setter = jest.fn()
  const {rerender} = renderHook(
    ({message}: {message: string}) =>
      useExtractEmbedFromFacets(message, setter),
    {initialProps: {message: 'plain text'}},
  )
  expect(setter).not.toHaveBeenCalled()
  rerender({
    message: '😀 ' + postLink + ' ' + inviteLink + ' https://example.test/',
  })
  expect(setter).toHaveBeenLastCalledWith(inviteLink)
  rerender({message: 'another sentence ' + inviteLink})
  expect(setter).toHaveBeenCalledTimes(1)
  rerender({message: inviteLink + ' ' + otherPostLink})
  expect(setter).toHaveBeenLastCalledWith(otherPostLink)
  rerender({message: 'plain text'})
  expect(setter).toHaveBeenCalledTimes(2)
})

it('renders post and invite statuses with original SDK instances and removes after layout animation', async () => {
  const setEmbed = (value: string | undefined) =>
    mockEvents.push(['embed', value])
  jest.spyOn(LayoutAnimation, 'configureNext').mockImplementation(config => {
    mockEvents.push(['layout', config])
  })
  const embed = {type: 'post' as const, uri}
  const screen = await renderAsync(
    wrap(<MessageInputEmbed embed={embed} setEmbed={setEmbed} />),
  )
  expect(screen.getByText('loading post')).toBeTruthy()
  mockQuery = {status: 'error'}
  await screen.rerenderAsync(
    wrap(<MessageInputEmbed embed={{...embed}} setEmbed={setEmbed} />),
  )
  expect(screen.getByText(translation('Could not fetch post'))).toBeTruthy()
  mockQuery = {status: 'success', data: mockPost}
  await screen.rerenderAsync(
    wrap(<MessageInputEmbed embed={{...embed}} setEmbed={setEmbed} />),
  )
  expect(screen.getByText('Post content')).toBeTruthy()
  expect(mockRich.mock.calls.at(-1)![0].value).toBeInstanceOf(SdkRichText)
  expect(mockMeta.mock.calls.at(-1)![0]).toMatchObject({
    author,
    postUri: uri,
    postHref: '/post-link',
    showAvatar: true,
    linkDisabled: true,
  })
  expect(mockMakeLink.mock.calls.at(-1)).toEqual([author, 'post', 'abc'])
  expect(mockAlerts.mock.calls.at(-1)![0].post).toBe(mockPost)
  expect(mockMedia.mock.calls.at(-1)![0]).toHaveProperty('embed', undefined)
  fireEvent.press(screen.getByLabelText('Remove embed'))
  expect(mockEvents).toEqual([
    ['layout', LayoutAnimation.Presets.easeInEaseOut],
    ['embed', undefined],
  ])
  mockModeration = undefined
  await screen.rerenderAsync(
    wrap(<MessageInputEmbed embed={{...embed}} setEmbed={setEmbed} />),
  )
  expect(screen.queryByText('Post content')).toBeNull()
  const invite = {type: 'invite' as const, code: 'AbC1234'}
  await screen.rerenderAsync(
    wrap(<MessageInputEmbed embed={invite} setEmbed={setEmbed} />),
  )
  expect(screen.getByText('AbC1234:false')).toBeTruthy()
  expect(screen.getByText('loading invite')).toBeTruthy()
  mockInviteStatus = 'unavailable'
  await screen.rerenderAsync(
    wrap(<MessageInputEmbed embed={{...invite}} setEmbed={setEmbed} />),
  )
  expect(screen.getByText('unavailable invite')).toBeTruthy()
  mockInviteStatus = 'available'
  await screen.rerenderAsync(
    wrap(<MessageInputEmbed embed={{...invite}} setEmbed={setEmbed} />),
  )
  expect(screen.getByText('invite small')).toBeTruthy()
  act(() => {
    local.activate('de')
  })
  expect(screen.getByLabelText('Einbettung entfernen')).toBeTruthy()
  mockQuery = {status: 'error'}
  await screen.rerenderAsync(
    wrap(<MessageInputEmbed embed={{...embed}} setEmbed={setEmbed} />),
  )
  expect(screen.getByText('Post konnte nicht abgerufen werden')).toBeTruthy()
})

it('shows reply sender and actual preview text, and clears after layout animation', async () => {
  jest.spyOn(LayoutAnimation, 'configureNext').mockImplementation(config => {
    mockEvents.push(['layout', config])
  })
  const screen = await renderAsync(wrap(<MessageInputReply />))
  expect(screen.getByText('Alice')).toBeTruthy()
  expect(screen.getByText('Reply content')).toBeTruthy()
  fireEvent.press(screen.getByLabelText('Cancel reply'))
  expect(mockEvents).toEqual([
    ['layout', LayoutAnimation.Presets.easeInEaseOut],
    ['clear'],
  ])
  act(() => {
    local.activate('de')
  })
  expect(screen.getByLabelText('Antwort abbrechen')).toBeTruthy()
  mockReply = null
  await screen.rerenderAsync(wrap(<MessageInputReply />))
  expect(screen.queryByText('Reply content')).toBeNull()
})
