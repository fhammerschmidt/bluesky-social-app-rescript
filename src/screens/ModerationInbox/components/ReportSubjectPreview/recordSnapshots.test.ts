import {AtUri} from '@atproto/syntax'

import {type tools} from '#/lexicons'
import {getAtmosphereRecord} from './atmosphereRecord'
import {
  canShowBskyRecordSnapshot,
  getBskyRecordSnapshot,
} from './bskyRecordSnapshot'

jest.unmock('multiformats/cid')
const did = 'did:plc:abcdefghijklmnopqrstuvwx'
const createdAt = '2026-01-01T00:00:00.000Z'
const cid = 'bafyreif5n5m2ol4zppdwjwfcq36xsoqoxn2k2bnaineijucvhkpmh6of2q'
const postUri = `at://${did}/app.bsky.feed.post/3example`
const labels = {
  $type: 'com.atproto.label.defs#selfLabels',
  values: [{val: 'porn'}],
}
const cases = [
  {
    $type: 'app.bsky.feed.post',
    text: 'Hi',
    createdAt,
    facets: [],
    tags: ['tag'],
    langs: ['en'],
    labels,
  },
  {
    $type: 'app.bsky.feed.generator',
    displayName: 'Feed',
    did,
    createdAt,
    description: 'A feed',
    labels,
  },
  {
    $type: 'app.bsky.graph.list',
    name: 'List',
    purpose: 'app.bsky.graph.defs#curatelist',
    createdAt,
    labels,
  },
  {
    $type: 'app.bsky.graph.starterpack',
    name: 'Starter',
    list: `at://${did}/app.bsky.graph.list/example`,
    createdAt,
  },
  {
    $type: 'app.bsky.actor.status',
    status: 'app.bsky.actor.status#live',
    createdAt,
  },
  {
    $type: 'site.standard.document',
    title: 'Doc',
    site: 'https://example.test',
    publishedAt: createdAt,
    description: 'A doc',
    labels,
  },
  {
    $type: 'site.standard.publication',
    name: 'Pub',
    url: 'https://example.test',
    labels,
  },
  {
    $type: 'social.grain.gallery',
    title: 'Gallery',
    createdAt,
    description: 'A gallery',
    labels,
  },
  {$type: 'place.stream.livestream', title: 'Stream', createdAt},
]
it('returns validated record snapshots without rebuilding original fields', () => {
  const record = cases[0]
  const snapshot = getBskyRecordSnapshot(record.$type, record)
  expect(snapshot).toStrictEqual({
    kind: 'post',
    text: 'Hi',
    facets: record.facets,
    tags: record.tags,
    langs: record.langs,
    createdAt,
    labels: labels.values,
  })
  expect(snapshot?.labels).toBe(labels.values)
  if (snapshot?.kind === 'post') {
    expect(snapshot.facets).toBe(record.facets)
    expect(snapshot.tags).toBe(record.tags)
    expect(snapshot.langs).toBe(record.langs)
  }
  expect(
    getBskyRecordSnapshot(record.$type, {...record, text: ''}),
  ).toBeUndefined()
  expect(
    getBskyRecordSnapshot(record.$type, {...record, createdAt: 'not a date'}),
  ).toBeUndefined()
  expect(
    getBskyRecordSnapshot(record.$type, {
      ...record,
      labels: {$type: 'unknown.labels', values: []},
    })?.labels,
  ).toBeUndefined()
  for (const value of cases.slice(1, 5))
    expect(getBskyRecordSnapshot(value.$type, value)).toBeDefined()
  for (const value of cases.slice(5))
    expect(getAtmosphereRecord(value.$type, value)).toBeDefined()
  expect(getAtmosphereRecord('unknown.record', record)).toBeUndefined()
  expect(getBskyRecordSnapshot('unknown.record', record)).toBeUndefined()
  expect(
    getAtmosphereRecord('place.stream.livestream', cases[8]),
  ).toStrictEqual({title: 'Stream', description: undefined, labels: undefined})
})
it('requires valid DID and strong ref for reported record snapshots', () => {
  const record = cases[0]
  const subject = {
    $type: 'com.atproto.repo.strongRef',
    uri: postUri,
    cid,
  } as const
  const report = {subject, record} as Pick<
    tools.ozone.inbox.getReport.ReportView,
    'subject' | 'record'
  >
  expect(canShowBskyRecordSnapshot(new AtUri(postUri), report)).toBe(true)
  expect(
    canShowBskyRecordSnapshot(
      new AtUri('at://person.example/app.bsky.feed.post/3example'),
      report,
    ),
  ).toBe(false)
  expect(
    canShowBskyRecordSnapshot(new AtUri(postUri), {
      ...report,
      subject: {...subject, cid: 'invalid'},
    }),
  ).toBe(false)
  expect(
    canShowBskyRecordSnapshot(new AtUri(postUri), {...report, record: {}}),
  ).toBe(false)
})
