import {type ModerationOpts} from '@bsky/sdk/moderation'
import {renderHookAsync} from '@testing-library/react-native'

import {castAsShadow} from '#/state/cache/types'
import {
  type ConvoState,
  ConvoStatus,
} from '#/state/messages/convo/ConvoStateTypes'
import {useRecentChats} from '#/components/ShareDialog/RecentChatsQuery'
import {useShowChatGrid} from '#/components/ShareDialog/ShareSheetChatGrid'
import {type chat} from '#/lexicons'
import {useGroupChatSearch} from './useGroupChatSearch'
import {
  canBeAddedToGroup,
  canBeMessaged,
  canReact,
  type ConvoWithDetails,
  filterBlockedReactions,
  getConvoReportSubject,
  hasAlreadyReacted,
  hasReachedReactionLimit,
  localDateString,
  parseConvoView,
  resolveAllowGroupInvites,
} from './util'

type Convo = chat.bsky.convo.defs.ConvoView
type Profile = chat.bsky.actor.defs.ProfileViewBasic
const date = '2026-01-01T00:00:00Z'
const alice: Profile = {
  did: 'did:plc:alice',
  handle: 'alice.test',
  kind: {$type: 'chat.bsky.actor.defs#groupConvoMember', role: 'standard'},
}
const bob: Profile = {
  did: 'did:plc:bob',
  handle: 'bob.test',
  kind: {$type: 'chat.bsky.actor.defs#groupConvoMember', role: 'owner'},
}
const message = {
  $type: 'chat.bsky.convo.defs#messageView',
  id: 'm',
  rev: 'r',
  text: 'Hi',
  sender: {did: bob.did},
  sentAt: date,
} as const
const group: Convo = {
  id: 'g',
  rev: 'r',
  muted: false,
  unreadCount: 0,
  members: [alice, bob],
  lastMessage: message,
  kind: {
    $type: 'chat.bsky.convo.defs#groupConvo',
    name: 'Alpha team',
    createdAt: date,
    lockStatus: 'unlocked',
    memberCount: 2,
    memberLimit: 10,
    lockStatusModerationOverride: false,
  },
}
const otherGroup: Convo = {
  ...group,
  id: 'g2',
  kind: {
    $type: 'chat.bsky.convo.defs#groupConvo',
    name: 'Beta group',
    createdAt: date,
    lockStatus: 'unlocked',
    memberCount: 2,
    memberLimit: 10,
    lockStatusModerationOverride: false,
  },
}
const direct: Convo = {
  ...group,
  id: 'd',
  kind: {$type: 'chat.bsky.convo.defs#directConvo'},
  members: [
    {...alice, kind: {$type: 'chat.bsky.actor.defs#directConvoMember'}},
    {...bob, kind: {$type: 'chat.bsky.actor.defs#directConvoMember'}},
  ],
}
const opts: ModerationOpts = {
  userDid: alice.did,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const mockWarnings: string[] = []
type Page = {convos: Convo[]; cursor?: string}
let mockRecent: {pages: Page[]} | undefined
let mockGroups: {pages: Page[]} | undefined
let mockLoading = false
let mockHadChats: boolean | undefined
const mockStorageWrites: unknown[][] = []
const mockQueryCalls: {
  enabled?: boolean
  kind?: string
  status?: string
  lockStatus?: string
  limit?: number
}[] = []
jest.mock('#/alf', () => ({
  platform: ({default: value}: {default: string}) => value,
}))
jest.mock('#/logger', () => ({
  logger: {warn: (message: string) => mockWarnings.push(message)},
}))
jest.mock('#/storage', () => ({
  account: {
    get: () => mockHadChats,
    set: (key: unknown, value: unknown) => mockStorageWrites.push([key, value]),
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: alice.did}}),
}))
jest.mock('#/state/queries/messages/listConversations', () => ({
  useListConvosQuery: (options: (typeof mockQueryCalls)[number]) => {
    mockQueryCalls.push(options)
    return options.kind === 'group'
      ? {data: mockGroups, isLoading: mockLoading}
      : {data: mockRecent, isLoading: false}
  },
}))

beforeEach(() => {
  mockWarnings.length = 0
  mockQueryCalls.length = 0
  mockRecent = undefined
  mockGroups = undefined
  mockLoading = false
  mockHadChats = undefined
  mockStorageWrites.length = 0
})

it('preserves chat permission defaults, explicit group settings and block checks', () => {
  expect(canBeMessaged(bob)).toBe(false)
  const follows = {
    ...bob,
    viewer: {followedBy: 'at://did:plc:bob/app.bsky.graph.follow/f' as const},
  }
  expect(canBeMessaged(follows)).toBe(true)
  expect(canBeAddedToGroup(follows)).toBe(true)
  const open = {...bob, associated: {chat: {allowIncoming: 'all' as const}}}
  expect(canBeMessaged(open)).toBe(true)
  expect(canBeAddedToGroup(open)).toBe(true)
  expect(canBeAddedToGroup({...open, viewer: {blockedBy: true}})).toBe(false)
  expect(
    canBeAddedToGroup({
      ...open,
      associated: {chat: {allowIncoming: 'all', allowGroupInvites: 'none'}},
    }),
  ).toBe(false)
  expect(resolveAllowGroupInvites(undefined)).toBe('following')
  expect(resolveAllowGroupInvites({allowIncoming: 'none'})).toBe('none')
  expect(
    resolveAllowGroupInvites({allowIncoming: 'none', allowGroupInvites: 'all'}),
  ).toBe('all')
})

it('preserves reaction filtering, unknown reactor references and local date comparison', () => {
  const reaction: chat.bsky.convo.defs.ReactionView = {
    value: '👍',
    sender: {did: alice.did},
    createdAt: date,
  }
  const blocked: chat.bsky.convo.defs.ReactionView = {
    value: '♥',
    sender: {did: bob.did},
    createdAt: date,
  }
  const unknown: chat.bsky.convo.defs.ReactionView = {
    value: '👋',
    sender: {did: 'did:plc:unknown' as const},
    createdAt: date,
  }
  const reactions = [reaction, blocked, unknown]
  const profiles = new Map<string, Profile>([
    [alice.did, alice],
    [bob.did, {...bob, viewer: {blockedBy: true}}],
  ])
  const filtered = filterBlockedReactions(reactions, profiles)
  expect(filtered).toStrictEqual([reaction, unknown])
  expect(filtered[0]).toBe(reaction)
  expect(filtered[1]).toBe(unknown)
  expect(hasAlreadyReacted({...message, reactions}, alice.did, '👍')).toBe(true)
  expect(hasAlreadyReacted({...message, reactions}, bob.did, '👍')).toBe(false)
  expect(
    hasReachedReactionLimit(
      {
        ...message,
        reactions: [reaction, reaction, reaction, reaction, reaction],
      },
      alice.did,
    ),
  ).toBe(true)
  expect(hasReachedReactionLimit({...message, reactions}, alice.did)).toBe(
    false,
  )
  expect(localDateString(new Date(2026, 0, 2))).toBe('2026-0-2')
  expect(localDateString(new Date(NaN))).toBe('NaN-NaN-NaN')
})

it('retains parsed conversation object references, group owner, warnings and report subjects', () => {
  const parsed = parseConvoView(group, alice.did)
  expect(parsed?.kind).toBe('group')
  expect(parsed?.view).toBe(group)
  expect(parsed?.details).toBe(group.kind)
  expect(parsed?.members).toBe(group.members)
  expect(parsed?.primaryMember).toBe(bob)
  expect(parsed && getConvoReportSubject(parsed, alice.did)).toStrictEqual({
    convoId: 'g',
    did: bob.did,
  })
  const noOwner = parseConvoView({...group, members: [alice]}, alice.did)
  expect(noOwner?.primaryMember).toBeUndefined()
  expect(noOwner && getConvoReportSubject(noOwner, alice.did)).toBeNull()
  expect(
    parseConvoView(
      {...group, members: [{...alice, kind: undefined}]},
      alice.did,
    ),
  ).toBeNull()
  expect(mockWarnings).toEqual([
    'Expected a GroupConvoMember, got an unknown kind of member',
  ])
  const parsedDirect = parseConvoView(direct, alice.did)
  expect(parsedDirect?.primaryMember).toBe(direct.members[1])
  const report = parsedDirect && getConvoReportSubject(parsedDirect, alice.did)
  expect(report).toStrictEqual({view: 'convo', convoId: 'd', message})
  if (report && 'message' in report) expect(report.message).toBe(message)
  const ownLast = parseConvoView(
    {...direct, lastMessage: {...message, sender: {did: alice.did}}},
    alice.did,
  )
  expect(ownLast && getConvoReportSubject(ownLast, alice.did)).toStrictEqual({
    convoId: 'd',
    did: bob.did,
  })
})

function state(convo: ConvoWithDetails | undefined): ConvoState {
  return {
    status: ConvoStatus.Uninitialized,
    items: [],
    convo,
    error: undefined,
    isFetchingHistory: false,
    hasAllHistory: false,
    deleteMessage: undefined,
    sendMessage: undefined,
    fetchMessageHistory: undefined,
    markConvoAccepted: undefined,
    addReaction: undefined,
    removeReaction: undefined,
  }
}

it('retains the different direct and group moderation reaction policies', () => {
  const g = parseConvoView(group, alice.did)!
  const d = parseConvoView(direct, alice.did)!
  const blockedBy = castAsShadow({...bob, viewer: {blockedBy: true}})
  const blocking = castAsShadow({
    ...bob,
    viewer: {blocking: 'at://did:plc:alice/app.bsky.graph.block/b' as const},
  })
  expect(
    canReact({
      convoState: state(d),
      primaryMember: blockedBy,
      moderationOpts: opts,
    }),
  ).toBe(false)
  expect(
    canReact({
      convoState: state(g),
      primaryMember: blockedBy,
      moderationOpts: opts,
    }),
  ).toBe(true)
  expect(
    canReact({
      convoState: state(g),
      primaryMember: blocking,
      moderationOpts: opts,
    }),
  ).toBe(false)
  const locked =
    g.kind === 'group'
      ? {...g, details: {...g.details, lockStatus: 'locked' as const}}
      : g
  expect(
    canReact({
      convoState: state(locked),
      primaryMember: undefined,
      moderationOpts: undefined,
    }),
  ).toBe(false)
  expect(
    canReact({
      convoState: state(undefined),
      primaryMember: undefined,
      moderationOpts: undefined,
    }),
  ).toBe(true)
})

it('keeps groups matched to the last completed people search and uses complete recent data', async () => {
  mockRecent = {pages: [{convos: [group, otherGroup]}]}
  const h = await renderHookAsync(useGroupChatSearch, {
    initialProps: {searchText: 'alpha', enabled: true, isPeopleLoading: false},
  })
  try {
    expect(h.result.current.groups.map(g => g.view.id)).toEqual(['g'])
    expect(h.result.current.groups[0].view).toBe(group)
    expect(mockQueryCalls.at(-1)).toStrictEqual({
      enabled: false,
      status: 'accepted',
      lockStatus: 'unlocked',
      kind: 'group',
      limit: 100,
    })
    await h.rerenderAsync({
      searchText: 'beta',
      enabled: true,
      isPeopleLoading: true,
    })
    expect(h.result.current.groups.map(g => g.view.id)).toEqual(['g'])
    await h.rerenderAsync({
      searchText: 'beta',
      enabled: true,
      isPeopleLoading: false,
    })
    expect(h.result.current.groups.map(g => g.view.id)).toEqual(['g2'])
    mockRecent = {pages: [{convos: [group], cursor: 'more'}]}
    mockLoading = true
    await h.rerenderAsync({
      searchText: 'beta',
      enabled: true,
      isPeopleLoading: false,
    })
    expect(h.result.current).toStrictEqual({groups: [], isLoading: true})
    expect(mockQueryCalls.at(-1)?.enabled).toBe(true)
    mockGroups = {pages: [{convos: [otherGroup]}]}
    mockLoading = false
    await h.rerenderAsync({
      searchText: 'beta',
      enabled: true,
      isPeopleLoading: false,
    })
    expect(h.result.current.groups[0].view).toBe(otherGroup)
    await h.rerenderAsync({
      searchText: 'beta',
      enabled: false,
      isPeopleLoading: false,
    })
    expect(h.result.current.groups).toEqual([])
  } finally {
    await h.unmountAsync()
  }
})

it('share recent chats filter accepted data before truncating, preserving source references and grid query size', async () => {
  const rejected: Convo[] = [
    {...group, id: 'muted', muted: true},
    {...group, id: 'ownerMissing', members: [alice]},
    {
      ...direct,
      id: 'deleted',
      members: [
        direct.members[0],
        {...direct.members[1], handle: 'missing.invalid'},
      ],
    },
  ]
  const many = Array.from({length: 35}, (_, i) => ({
    ...group,
    id: `share-${i}`,
  }))
  mockRecent = {pages: [{convos: [...rejected, ...many]}]}
  const h = await renderHookAsync(useRecentChats, {
    initialProps: {layout: 'grid', enabled: true},
  })
  try {
    expect(h.result.current?.map(item => item.convo.view.id)).toEqual(
      many.slice(0, 24).map(c => c.id),
    )
    expect(h.result.current?.[0].convo.view).toBe(many[0])
    expect(h.result.current?.[0].primaryMember).toBe(bob)
    expect(mockQueryCalls.at(-1)).toStrictEqual({
      enabled: true,
      status: 'accepted',
      lockStatus: 'unlocked',
      limit: 30,
    })
    await h.rerenderAsync({layout: 'row', enabled: false})
    expect(h.result.current).toHaveLength(10)
    expect(mockQueryCalls.at(-1)).toStrictEqual({
      enabled: false,
      status: 'accepted',
      lockStatus: 'unlocked',
      limit: undefined,
    })
    mockRecent = undefined
    await h.rerenderAsync({layout: 'row', enabled: true})
    expect(h.result.current).toBeUndefined()
  } finally {
    await h.unmountAsync()
  }
})

it('share chat grid uses its initial account preference until data loads, then persists actual results', async () => {
  mockHadChats = false
  const h = await renderHookAsync(useShowChatGrid, {initialProps: true})
  try {
    expect(h.result.current).toBe(false)
    expect(mockStorageWrites).toEqual([])
    mockRecent = {pages: [{convos: [group]}]}
    await h.rerenderAsync(true)
    expect(h.result.current).toBe(true)
    expect(mockStorageWrites).toContainEqual([
      [alice.did, 'shareSheetHasChats'],
      true,
    ])
    mockRecent = undefined
    await h.rerenderAsync(true)
    expect(h.result.current).toBe(false)
    mockRecent = {pages: [{convos: []}]}
    await h.rerenderAsync(true)
    expect(h.result.current).toBe(false)
    expect(mockStorageWrites).toContainEqual([
      [alice.did, 'shareSheetHasChats'],
      false,
    ])
    await h.rerenderAsync(false)
    expect(h.result.current).toBe(false)
    expect(mockQueryCalls.at(-1)?.enabled).toBe(false)
  } finally {
    await h.unmountAsync()
  }
})
