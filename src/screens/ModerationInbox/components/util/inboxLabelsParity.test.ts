import {type tools} from '#/lexicons'
import {
  appealAction,
  appealReference,
  currentAccountAction,
  isAppealDecision,
} from './accountActions'
import {
  getAccountEnforcement,
  getAccountPreview,
  getHasActiveStrikes,
} from './accountData'
import {getNoticeLabels} from './noticeLabels'
import {getReportActionLabel} from './reportActionLabel'
import {getReportSubjectLabel, type ReportSubject} from './reportSubjectLabel'

type Detail = tools.ozone.inbox.getActionedSubject.$OutputBody
type Action = tools.ozone.inbox.defs.ActionView
const before = '2025-01-01T00:00:00Z',
  after = '2025-01-02T00:00:00Z',
  later = '2025-01-03T00:00:00Z'
const repo = {
  $type: 'com.atproto.admin.defs#repoRef',
  did: 'did:plc:owner',
} as const
const post = {
  $type: 'com.atproto.repo.strongRef',
  uri: 'at://did:plc:owner/app.bsky.feed.post/abc',
  cid: 'bafyreigh2akiscaildc2w453mjxcn6dc5mqsg3qkbn5wyr3oz5lxubulza',
} as const
const action = (type: string, extra: Partial<Action> = {}): Action => ({
  id: 4_294_967_399,
  type,
  createdAt: after,
  ...extra,
})
const detail = (
  subject: Detail['subject'],
  state: Detail['enforcement']['state'],
  actions: Action[],
  appeal?: Detail['appeal'],
): Detail => ({
  src: 'did:plc:moderation',
  subject,
  enforcement: {state},
  actions,
  appeal,
  isRead: false,
  createdAt: before,
  updatedAt: later,
})

test('report resolution and action label precedence preserves all named action descriptors', () => {
  const labels = {
    contentRemoved: 'Content removed',
    contentRestored: 'Content restored',
    accountSuspended: 'Account suspended',
    accountTakedown: 'Account taken down',
    accountRestored: 'Account restored',
    labelApplied: 'Label applied',
    labelRemoved: 'Label removed',
    communicationSent: 'Communication sent',
    reportingRestricted: 'Reporting restricted',
    credentialsRevoked: 'Credentials revoked',
    other: 'Action taken',
  }
  for (const [lastActionTaken, label] of Object.entries(labels)) {
    expect(
      getReportActionLabel({status: 'pending', lastActionTaken})?.message,
    ).toBe(label)
    expect(
      getReportActionLabel({
        status: 'resolved',
        lastActionTaken,
        resolutionOutcome: 'noAction',
      })?.message,
    ).toBe('Reviewed, no action taken')
  }
  expect(
    getReportActionLabel({status: 'pending', lastActionTaken: ''})?.message,
  ).toBe('Awaiting review')
  expect(getReportActionLabel({status: 'resolved'})?.message).toBe(
    'Report resolved',
  )
  expect(
    getReportActionLabel({status: '', resolutionOutcome: 'actionTaken'})
      ?.message,
  ).toBe('Action taken')
  expect(getReportActionLabel({status: ''})).toBeUndefined()
})
test('report subject labels preserve ordered chat/URI/account discrimination and named placeholders', () => {
  const collectionLabels = {
    'app.bsky.feed.post': 'Post',
    'app.bsky.actor.status': 'Account status',
    'place.stream.livestream': 'Livestream',
    'site.standard.document': 'Article',
    'site.standard.publication': 'Publication',
    'social.grain.gallery': 'Gallery',
    'app.bsky.graph.list': 'List',
    'app.bsky.feed.generator': 'Feed',
    'other.example.collection': 'Content',
  }
  for (const [collection, label] of Object.entries(collectionLabels)) {
    const subject = {
      ...post,
      uri: `at://did:plc:owner/${collection}/abc` as const,
    }
    expect(getReportSubjectLabel(subject).message).toBe(label)
    expect(getReportSubjectLabel(subject, {authorName: 'Owner'})).toMatchObject(
      {message: `${label} by {authorName}`, values: {authorName: 'Owner'}},
    )
  }
  const starter = {
    ...post,
    uri: 'at://did:plc:owner/app.bsky.graph.starterpack/abc',
  } as const
  expect(
    getReportSubjectLabel(starter, {starterPackName: 'Friends'}),
  ).toMatchObject({
    message: 'Starter Pack “{starterPackName}”',
    values: {starterPackName: 'Friends'},
  })
  // Malformed/unrecognized network payloads intentionally bypass Lexicon types in this test.
  const rawSubject = (value: unknown) => value as ReportSubject
  const chat = {
    $type: 'example.unknown.record',
    convoId: '',
    uri: post.uri,
  }
  expect(
    getReportSubjectLabel(rawSubject(chat), {authorName: 'Owner'}).message,
  ).toBe('Conversation with {authorName}')
  expect(
    getReportSubjectLabel(rawSubject({...chat, messageId: 'message'})).message,
  ).toBe('Direct message')
  expect(
    getReportSubjectLabel(
      rawSubject({$type: 'example.unknown.record', uri: 42}),
    ).message,
  ).toBe('Content')
  expect(
    getReportSubjectLabel(
      rawSubject({
        $type: 'example.unknown.record',
        uri: 'invalid',
        did: repo.did,
      }),
    ).message,
  ).toBe('Account unknown')
  expect(getReportSubjectLabel(repo, {authorName: 'Owner'})).toMatchObject({
    message: 'Account {authorName}',
    values: {authorName: 'Owner'},
  })
})
test('appeal actions preserve exact active object and native large action IDs', () => {
  for (const kind of [
    'contentRemoved',
    'accountSuspended',
    'accountTakedown',
    'labelApplied',
  ])
    expect(isAppealDecision(action(kind))).toBe(true)
  expect(isAppealDecision(action('contentRestored'))).toBe(false)
  const reversed = action('accountSuspended', {reversedAt: later}),
    active = action('accountSuspended', {id: 4_294_967_400}),
    label = action('labelApplied')
  const actions = [action('communicationSent'), reversed, label, active]
  const data = detail(repo, 'suspended', actions)
  expect(currentAccountAction(data, actions)).toBe(active)
  expect(appealAction(data, actions)).toBe(active)
  expect(appealAction(detail(post, 'none', actions), actions)).toBe(label)
  expect(appealReference(data, active)).toStrictEqual({
    $type: 'tools.ozone.inbox.appealActionedSubject#actionRef',
    id: 4_294_967_400,
  })
  expect(appealReference(detail(repo, 'takendown', []))).toStrictEqual({
    $type: 'tools.ozone.inbox.appealActionedSubject#takedownRef',
  })
  expect(appealReference(detail(post, 'removed', []))).toBeUndefined()
})
test('notice label/date precedence keeps approved restoration, older decisions, pending appeal and native hour rounding', () => {
  const removed = action('contentRemoved', {reversedAt: later})
  const approved = getNoticeLabels(
    detail(post, 'none', [removed], {
      state: 'resolved',
      outcome: 'approved',
      resolvedAt: later,
    }),
  )
  expect(approved.header.message).toBe('Appeal approved')
  expect(approved.blockHeader.message).toBe('Restored post')
  expect(approved.appealSummary.message).toContain(
    'Your post has been restored',
  )
  expect(approved.date).toBe(later)
  expect(approved.appealResolved).toBe(true)
  const old = getNoticeLabels(
    detail(post, 'removed', [action('contentRemoved')], {
      state: 'resolved',
      outcome: 'approved',
      resolvedAt: before,
    }),
  )
  expect(old.header.message).toBe('Your post was removed')
  expect(old.appealResolved).toBe(false)
  expect(old.blockHeader.message).toBe('Removed post')
  const pending = getNoticeLabels(
    detail(repo, 'takendown', [action('accountTakedown')], {
      state: 'pending',
      appealedAt: before,
    }),
  )
  expect(pending.header.message).toBe('Appeal under review')
  expect(pending.blockHeader.message).toBe('Limited profile')
  expect(pending.date).toBe(before)
  const suspension = getNoticeLabels(
    detail(post, 'none', [
      action('accountSuspended', {expiresAt: '2025-01-02T01:30:00Z'}),
    ]),
  )
  expect(suspension.header.message).toBe(
    'Your account was temporarily suspended for {hours, plural, one {# hour} other {# hours}}',
  )
  expect(suspension.header.values).toEqual({hours: 2})
  expect(getNoticeLabels(detail(repo, 'none', [])).header.message).toBe(
    'Moderation notice',
  )
})
test('unknown account guards preserve inherited fields, explicit undefined, arbitrary profile identity and valid expiry dates', () => {
  const profile = {extra: Symbol('raw')}
  const inherited = Object.create({
    hasActiveStrikes: true,
    account: Object.create({handle: 'owner.test', profile}),
    enforcement: Object.create({state: 'suspended', expiresAt: later}),
  })
  expect(getHasActiveStrikes(inherited)).toBe(true)
  expect(getAccountPreview(inherited)).toStrictEqual({
    handle: 'owner.test',
    profile,
  })
  expect(getAccountPreview(inherited)?.profile).toBe(profile)
  expect(getAccountEnforcement(inherited)).toStrictEqual({
    state: 'suspended',
    expiresAt: later,
  })
  for (const sample of [
    undefined,
    null,
    false,
    true,
    0,
    1,
    '',
    'x',
    [],
    {},
    () => {},
  ]) {
    expect(getHasActiveStrikes(sample)).toBeUndefined()
    expect(getAccountPreview(sample)).toBeUndefined()
    expect(getAccountEnforcement(sample)).toBeUndefined()
  }
  expect(getHasActiveStrikes({hasActiveStrikes: false})).toBe(false)
  expect(getHasActiveStrikes({hasActiveStrikes: 1})).toBeUndefined()
  expect(getAccountPreview({account: {handle: 42}})).toStrictEqual({
    handle: undefined,
    profile: undefined,
  })
  expect(
    getAccountEnforcement({enforcement: {state: 'removed'}}),
  ).toBeUndefined()
  for (const expiresAt of [undefined, null, 0, 'invalid'])
    expect(
      getAccountEnforcement({enforcement: {state: 'takendown', expiresAt}}),
    ).toStrictEqual({state: 'takendown', expiresAt: undefined})
})
test('native guard repeats property reads as in original when accessors/proxies are present', () => {
  const trace: string[] = []
  let calls = 0
  const data = new Proxy(
    {
      get hasActiveStrikes() {
        calls++
        return calls === 1 ? true : false
      },
    },
    {
      has(target, key) {
        trace.push(`has:${String(key)}`)
        return Reflect.has(target, key)
      },
      get(target, key, receiver) {
        trace.push(`get:${String(key)}`)
        return Reflect.get(target, key, receiver)
      },
    },
  )
  expect(getHasActiveStrikes(data)).toBe(false)
  expect(trace).toEqual([
    'has:hasActiveStrikes',
    'get:hasActiveStrikes',
    'get:hasActiveStrikes',
  ])
  expect(calls).toBe(2)
  const profile = {raw: true}
  const reads: string[] = []
  const account = new Proxy(
    {handle: 'h', profile},
    {
      has(target, key) {
        reads.push(`has:${String(key)}`)
        return Reflect.has(target, key)
      },
      get(target, key, receiver) {
        reads.push(`get:${String(key)}`)
        return Reflect.get(target, key, receiver)
      },
    },
  )
  expect(getAccountPreview({account})?.profile).toBe(profile)
  expect(reads).toEqual([
    'has:handle',
    'get:handle',
    'get:handle',
    'has:profile',
    'get:profile',
  ])
})
