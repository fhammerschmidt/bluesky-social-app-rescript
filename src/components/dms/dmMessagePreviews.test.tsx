import {type PropsWithChildren} from 'react'
import {
  getMain,
  type Procedure,
  type Query,
  XrpcResponseError,
} from '@atproto/lex'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderHookAsync} from '@testing-library/react-native'

import {bskyAppHost, toShortUrl} from '#/lib/strings/urlHelpers'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app, chat} from '#/lexicons'
import {getAddGroupMembersErrorMessage} from './getAddGroupMembersErrorMessage'
import {getMessageInfo, isDidBlockedInConvo} from './getMessageInfo'
import {getReactionInfo} from './getReactionInfo'
import {getSystemMessageInfo} from './getSystemMessageInfo'
import {useReplyPreviewText} from './replyPreview'

jest.mock('#/alf', () => ({}))
jest.mock('#/env', () => ({IS_INTERNAL: false}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (icon: unknown) => icon,
}))

type Profile = chat.bsky.actor.defs.ProfileViewBasic
type Convo = chat.bsky.convo.defs.ConvoView
type Message = chat.bsky.convo.defs.MessageView & {
  $type: 'chat.bsky.convo.defs#messageView'
}
const date = '2026-01-01T00:00:00Z'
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
const charlie: Profile = {did: 'did:plc:charlie', handle: 'charlie.test'}
const message: Message = {
  $type: 'chat.bsky.convo.defs#messageView',
  id: 'm',
  rev: 'r',
  text: 'Hello',
  sender: {did: bob.did},
  sentAt: date,
}
const convo: Convo = {
  id: 'c',
  rev: 'r',
  muted: false,
  members: [alice, bob, charlie],
  unreadCount: 0,
  kind: {
    $type: 'chat.bsky.convo.defs#groupConvo',
    name: 'Chat',
    createdAt: date,
    lockStatus: 'unlocked',
    memberCount: 3,
    memberLimit: 10,
    lockStatusModerationOverride: false,
  },
  lastMessage: message,
}
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const invite: Message['embed'] = {
  $type: 'chat.bsky.embed.joinLink#view',
  joinLinkPreview: {
    $type: 'chat.bsky.group.defs#joinLinkPreviewView',
    code: 'abcdefgh',
    name: 'Chat',
    owner: alice,
    convoId: 'c',
    joinRule: 'anyone',
    memberCount: 3,
    memberLimit: 10,
    requireApproval: false,
  },
}
const bobAuthor: app.bsky.actor.defs.ProfileViewBasic = {
  did: bob.did,
  handle: bob.handle,
  displayName: bob.displayName,
}
const quote = {
  $type: 'app.bsky.embed.record#view',
  record: {
    $type: 'app.bsky.embed.record#viewRecord',
    uri: 'at://did:plc:bob/app.bsky.feed.post/abc',
    cid: 'bafyreicl6ujc6ncfktctxxroxognfn7d2fqavvrryoc2lv6m4i6hpbkfti',
    author: bobAuthor,
    value: {},
    indexedAt: date,
  },
} satisfies NonNullable<Message['embed']>

beforeEach(() => i18n.activate('en'))

it('preserves translated message prefixes, blocked profile shadow and original reportable message', () => {
  const props = {convo, currentAccountDid: alice.did, i18n}
  const other = getMessageInfo(props)
  expect(other).toStrictEqual({
    message: 'Bob: Hello',
    sentAt: date,
    reportableMessage: message,
    isBlockedMessage: false,
  })
  expect(other?.reportableMessage).toBe(message)
  const own = getMessageInfo({...props, currentAccountDid: bob.did})
  expect(own).toStrictEqual({
    message: 'You: Hello',
    sentAt: date,
    reportableMessage: undefined,
    isBlockedMessage: false,
  })
  const blocked = {...bob, viewer: {blockedBy: true}}
  expect(
    getMessageInfo({...props, primaryProfile: blocked})?.isBlockedMessage,
  ).toBe(true)
  expect(
    isDidBlockedInConvo({
      did: bob.did,
      members: [blocked],
      primaryProfile: bob,
    }),
  ).toBe(false)
  expect(
    getMessageInfo({...props, convo: {...convo, lastMessage: undefined}}),
  ).toBeNull()
  expect(
    getMessageInfo({
      ...props,
      convo: {...convo, lastMessage: {...message, text: '', embed: invite}},
    })?.message,
  ).toBe('Bob: (chat invite link)')
  expect(
    getMessageInfo({
      ...props,
      convo: {...convo, lastMessage: {...message, text: ''}},
    })?.message,
  ).toBeNull()
})

it('preserves reaction previews and hides them for either blocked reactor or original sender', () => {
  const reaction = {
    $type: 'chat.bsky.convo.defs#messageAndReactionView',
    message,
    reaction: {value: '👍', sender: {did: charlie.did}, createdAt: date},
  } as const
  const props = {
    convo: {...convo, lastReaction: reaction},
    currentAccountDid: alice.did,
    i18n,
  }
  const result = getReactionInfo(props)
  expect(result?.message).toContain('reacted 👍 to "Hello"')
  expect(result?.isBlocked).toBe(false)
  expect(result?.createdAt).toBe(date)
  expect(
    getReactionInfo({
      ...props,
      primaryProfile: {...charlie, viewer: {blockedBy: true}},
    })?.isBlocked,
  ).toBe(true)
  expect(
    getReactionInfo({
      ...props,
      primaryProfile: {...bob, viewer: {blockedBy: true}},
    })?.isBlocked,
  ).toBe(true)
  expect(
    getReactionInfo({...props, currentAccountDid: charlie.did})?.message,
  ).toBe('You reacted 👍 to "Hello"')
  expect(
    getReactionInfo({...props, convo: {...convo, lastReaction: undefined}}),
  ).toBeNull()
})

it('retains the original action profile and translated system messages', () => {
  const profiles = new Map([[bob.did, bob]])
  const added = {
    $type: 'chat.bsky.convo.defs#systemMessageDataAddMember',
    role: 'standard',
    member: {did: bob.did},
    addedBy: {did: alice.did},
  } as const
  const info = getSystemMessageInfo(added, profiles)
  expect(info && i18n._(info.message)).toBe('Bob was added to the group')
  expect(info?.action?.kind).toBe('profile')
  expect(info?.action?.kind === 'profile' && info.action.profile).toBe(bob)
  const missing = getSystemMessageInfo(added, new Map(), {short: true})
  expect(missing && i18n._(missing.message)).toBe('Someone was added')
  expect(missing && Object.keys(missing)).toEqual(['Icon', 'message', 'action'])
  const locked = getSystemMessageInfo(
    {
      $type: 'chat.bsky.convo.defs#systemMessageDataLockConvo',
      lockedBy: {did: alice.did},
    },
    profiles,
  )
  expect(locked && i18n._(locked.message)).toBe('Chat locked')
  expect(locked && Object.keys(locked)).toEqual(['Icon', 'message'])
  const title = getSystemMessageInfo(
    {
      $type: 'chat.bsky.convo.defs#systemMessageDataEditGroup',
      newName: 'New title',
    },
    profiles,
  )
  expect(title && i18n._(title.message)).toBe('Chat title changed to New title')
  const link = getSystemMessageInfo(
    {$type: 'chat.bsky.convo.defs#systemMessageDataCreateJoinLink'},
    profiles,
  )
  expect(link?.action).toStrictEqual({kind: 'inviteLink'})
})

it('preserves verbatim reply text and distinguishes quoted posts and invite-link states', async () => {
  const h = await renderHookAsync(
    ({tick}: {tick: number}) => ({tick, format: useReplyPreviewText()}),
    {wrapper, initialProps: {tick: 0}},
  )
  try {
    expect(
      h.result.current.format({
        ...message,
        text: '  real text  ',
        embed: invite,
      }),
    ).toStrictEqual({text: '  real text  ', subtle: false})
    expect(
      h.result.current.format({...message, text: '  ', embed: invite}),
    ).toStrictEqual({text: bskyAppHost + '/chat/abcdefgh', subtle: true})
    expect(
      h.result.current.format({
        ...message,
        text: '',
        embed: {
          $type: 'chat.bsky.embed.joinLink#view',
          joinLinkPreview: {
            $type: 'chat.bsky.group.defs#disabledJoinLinkPreviewView',
            code: 'abcdefgh',
          },
        },
      }),
    ).toStrictEqual({text: '(disabled chat invite link)', subtle: true})
    expect(
      h.result.current.format({
        ...message,
        text: '',
        embed: {
          $type: 'chat.bsky.embed.joinLink#view',
          joinLinkPreview: {
            $type: 'chat.bsky.group.defs#invalidJoinLinkPreviewView',
            code: 'abcdefgh',
          },
        },
      }),
    ).toStrictEqual({text: '(invalid chat invite link)', subtle: true})
    expect(
      h.result.current.format({...message, text: '', embed: quote}),
    ).toStrictEqual({text: '(quoted post)', subtle: true})
    expect(
      h.result.current.format({...message, text: '', embed: undefined}),
    ).toStrictEqual({text: '(no text)', subtle: true})
    const uri = 'https://example.test/article'
    const external: Message['embed'] = {
      ...quote,
      record: {
        ...quote.record,
        embeds: [
          {
            $type: 'app.bsky.embed.external#view',
            external: {uri, title: 'Title', description: 'Description'},
          },
        ],
      },
    }
    expect(
      h.result.current.format({...message, text: '', embed: external}),
    ).toStrictEqual({text: toShortUrl(uri), subtle: true})
    const initial = h.result.current.format
    await h.rerenderAsync({tick: 1})
    expect(h.result.current.tick).toBe(1)
    expect(h.result.current.format).not.toBe(initial)
  } finally {
    await h.unmountAsync()
  }
})

function responseError(method: Procedure | Query, error: string) {
  return new XrpcResponseError(
    method,
    new Response(JSON.stringify({error}), {
      status: 400,
      headers: {'content-type': 'application/json'},
    }),
    {encoding: 'application/json', body: {error}},
  )
}

it('keeps method-specific group error classification', () => {
  const translate = (error: unknown) =>
    i18n._(getAddGroupMembersErrorMessage(error))
  expect(
    translate(
      responseError(getMain(chat.bsky.group.addMembers), 'BlockedSubject'),
    ),
  ).toBe(
    'Members could not be added because you have blocked one of the selected accounts.',
  )
  expect(
    translate(
      responseError(getMain(chat.bsky.group.addMembers), 'BlockedActor'),
    ),
  ).toBe(
    'Members could not be added because one of the selected accounts has blocked you.',
  )
  expect(
    translate(
      responseError(getMain(chat.bsky.group.addMembers), 'ConvoLocked'),
    ),
  ).toBe('Failed to add members')
  expect(translate(new Error('BlockedSubject'))).toBe('Failed to add members')
  expect(
    translate(
      responseError(getMain(chat.bsky.convo.getConvo), 'BlockedSubject'),
    ),
  ).toBe('Failed to add members')
})
