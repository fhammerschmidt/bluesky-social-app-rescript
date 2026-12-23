import {Client} from '@atproto/lex'
import {
  interpretLabelValueDefinition,
  LABELS,
  moderateProfile,
  type ModerationOpts,
  type ModerationUI,
} from '@bsky/sdk/moderation'
import {renderHookAsync} from '@testing-library/react-native'

import {type AppModerationCause} from '#/components/Pills'
import {type app, type com} from '#/lexicons'
import {
  ADULT_CONTENT_LABELS,
  filterUserFacingLabels,
  getLabelingServiceTitle,
  getModerationCauseKey,
  isAppLabeler,
  isJustAMute,
  isLabelerSubscribed,
  labelIsHideableOffense,
  lookupLabelValueDefinition,
  moduiContainsHideableOffense,
  OTHER_SELF_LABELS,
  SELF_LABELS,
  useLabelSubject,
} from '../moderation'
import {isBlockedOrBlocking, isMuted} from './blockedAndMuted'
import {createSanitizedDisplayName} from './createSanitizedDisplayName'

const owner = 'did:plc:owner'
const labeler = 'did:plc:labeler'
const list: app.bsky.graph.defs.ListViewBasic = {
  uri: 'at://did:plc:owner/app.bsky.graph.list/abc',
  cid: 'bafyreicl6ujc6ncfktctxxroxognfn7d2fqavvrryoc2lv6m4i6hpbkfti',
  name: 'Muted accounts',
  purpose: 'app.bsky.graph.defs#modlist',
}
const profile: app.bsky.actor.defs.ProfileViewBasic = {
  did: owner,
  handle: 'EXAMPLE.test',
}
const makeLabel = (
  val: string,
  src: com.atproto.label.defs.Label['src'] = owner,
): com.atproto.label.defs.Label => ({
  val,
  src,
  uri: owner,
  cts: '2026-01-01T00:00:00Z',
})
const opts: ModerationOpts = {
  userDid: owner,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [{did: labeler, labels: {}}],
    mutedWords: [],
    hiddenPosts: [],
  },
}

it('keeps self-label arrays, user-facing filtering and custom/system distinction', () => {
  expect(ADULT_CONTENT_LABELS).toEqual(['sexual', 'nudity', 'porn'])
  expect(OTHER_SELF_LABELS).toEqual(['graphic-media'])
  expect(SELF_LABELS).toEqual([...ADULT_CONTENT_LABELS, ...OTHER_SELF_LABELS])
  const values = [
    makeLabel('!hide'),
    makeLabel('!takedown'),
    makeLabel('bot'),
    makeLabel('bot', labeler),
    makeLabel('sample'),
  ]
  const visible = filterUserFacingLabels(values, owner)
  expect(visible).toStrictEqual([values[3], values[4]])
  expect(visible[0]).toBe(values[3])
  expect(labelIsHideableOffense(values[0])).toBe(true)
  expect(labelIsHideableOffense(values[4])).toBe(false)
  const custom = interpretLabelValueDefinition(
    {
      identifier: 'sample',
      severity: 'inform',
      blurs: 'none',
      defaultSetting: 'ignore',
      locales: [],
    },
    labeler,
  )
  expect(lookupLabelValueDefinition('sample', [custom])).toBe(custom)
  expect(
    lookupLabelValueDefinition('!hide', [{...custom, identifier: '!hide'}]),
  ).toBe(LABELS['!hide'])
})

it('preserves moderation key source identities and existing SDK mute conditions', () => {
  const cause = {
    type: 'muted',
    source: {
      type: 'list',
      list,
    },
    priority: 6,
  } satisfies AppModerationCause
  expect(getModerationCauseKey(cause)).toBe(
    'muted:at://did:plc:owner/app.bsky.graph.list/abc',
  )
  const muted = moderateProfile(
    {...profile, did: labeler, viewer: {muted: true}},
    opts,
  ).ui('profileList')
  expect(isJustAMute(muted)).toBe(true)
  expect(moduiContainsHideableOffense(muted)).toBe(false)
  const imperative = {
    filters: [{type: 'label', label: makeLabel('!hide')}],
  } as ModerationUI
  expect(moduiContainsHideableOffense(imperative)).toBe(true)
  expect(isJustAMute(imperative)).toBe(false)
  expect(
    moduiContainsHideableOffense({filters: []} as unknown as ModerationUI),
  ).toBe(false)
})

it('preserves the labeler subscription object and display/mute values', () => {
  expect(isLabelerSubscribed(labeler, opts)).toBe(opts.prefs.labelers[0])
  expect(isLabelerSubscribed('did:plc:unknown', opts)).toBeUndefined()
  for (const did of Client.appLabelers) {
    expect(isAppLabeler(did)).toBe(true)
    expect(isLabelerSubscribed(did, opts)).toBe(true)
  }
  expect(isBlockedOrBlocking(profile)).toBe(false)
  expect(isBlockedOrBlocking({...profile, viewer: {blockedBy: true}})).toBe(
    true,
  )
  expect(isMuted({...profile, viewer: {muted: true}})).toBe(true)
  expect(isMuted({...profile, viewer: {muted: false, mutedByList: list}})).toBe(
    list,
  )
  expect(isMuted(profile)).toBeUndefined()
  expect(
    createSanitizedDisplayName({...profile, displayName: '  Ada ✓  '}),
  ).toBe('Ada')
  expect(createSanitizedDisplayName(profile, true)).toBe(
    getLabelingServiceTitle({handle: profile.handle}).replace('@', ''),
  )
})

it('keeps the subject variant and memo identity', async () => {
  const label = makeLabel('sample')
  const h = await renderHookAsync(
    ({label}: {label: com.atproto.label.defs.Label}) =>
      useLabelSubject({label}),
    {initialProps: {label}},
  )
  try {
    expect(h.result.current).toStrictEqual({subject: {did: owner}})
    const initial = h.result.current
    await h.rerenderAsync({label})
    expect(h.result.current).toBe(initial)
    const cid = 'bafyreicl6ujc6ncfktctxxroxognfn7d2fqavvrryoc2lv6m4i6hpbkfti'
    await h.rerenderAsync({label: {...label, cid}})
    expect(h.result.current).toStrictEqual({subject: {uri: owner, cid}})
  } finally {
    await h.unmountAsync()
  }
})
