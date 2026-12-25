import {
  maybeApplyGalleryOffsetStyles,
  POST_EMBED_NO_CONTENT_OFFSET,
  POST_META_NO_CONTENT_OFFSET,
} from './maybeApplyGalleryOffsetStyles'

let mockEnabled = false
const mockGate = jest.fn((_key: string) => mockEnabled)
jest.mock('#/analytics/features', () => ({
  Features: {PostGalleryEmbedEnable: 'gallery'},
  features: {isOn: (key: string) => mockGate(key)},
}))

type Props = Parameters<typeof maybeApplyGalleryOffsetStyles>[1]
const image = (length: number) => ({
  $type: 'app.bsky.embed.images',
  images: Array.from({length}, () => ({})),
})
const gallery = (length: number) => ({
  $type: 'app.bsky.embed.gallery',
  items: Array.from({length}, () => ({})),
})
const withMedia = (media: unknown) => ({
  $type: 'app.bsky.embed.recordWithMedia',
  media,
})
const cause = {type: 'muted', source: {type: 'user'}}
const makeProps = (embed: unknown, overrides: Record<string, unknown> = {}) =>
  ({
    post: {record: {$type: 'app.bsky.feed.post', embed, text: ''}},
    modui: {alert: false, inform: false, alerts: [], informs: []},
    ...overrides,
  }) as unknown as Props

beforeEach(() => {
  mockEnabled = false
  mockGate.mockClear()
})

test.each([
  [false, image(2), false],
  [true, image(2), true],
  [true, image(1), false],
  [true, image(0), true],
  [false, gallery(2), true],
  [false, gallery(1), false],
  [true, gallery(0), false],
  [false, withMedia(image(2)), false],
  [true, withMedia(image(2)), true],
  [true, withMedia(image(1)), false],
  [false, withMedia(gallery(2)), true],
  [true, withMedia(gallery(1)), false],
  [false, {$type: 'app.bsky.embed.video'}, false],
  [true, {}, false],
  [true, undefined, false],
  [true, withMedia(null), false],
] as const)(
  'offset gate %s, media %j, offset %s',
  (enabled, embed, expected) => {
    mockEnabled = enabled
    const props = makeProps(embed)
    expect(maybeApplyGalleryOffsetStyles('meta', props)).toBe(
      expected ? POST_META_NO_CONTENT_OFFSET : undefined,
    )
    expect(maybeApplyGalleryOffsetStyles('embed', props)).toBe(
      expected ? POST_EMBED_NO_CONTENT_OFFSET : undefined,
    )
    expect(mockGate.mock.calls).toEqual([['gallery'], ['gallery']])
  },
)

test('invalid record returns undefined before reading the gate; inherited typed media is accepted', () => {
  expect(
    maybeApplyGalleryOffsetStyles(
      'meta',
      makeProps(gallery(2), {post: {record: {$type: 'unknown'}}}),
    ),
  ).toBeUndefined()
  expect(mockGate).not.toHaveBeenCalled()
  const inherited = Object.assign(
    Object.create({$type: 'app.bsky.embed.gallery'}),
    {items: [{}, {}]},
  )
  expect(maybeApplyGalleryOffsetStyles('meta', makeProps(inherited))).toBe(
    POST_META_NO_CONTENT_OFFSET,
  )
})

test.each([
  {
    name: 'text',
    overrides: {
      post: {
        record: {$type: 'app.bsky.feed.post', embed: gallery(2), text: 'hello'},
      },
    },
  },
  {
    name: 'unique alert',
    overrides: {
      modui: {alert: true, inform: false, alerts: [cause, cause], informs: []},
    },
  },
  {
    name: 'inform',
    overrides: {
      modui: {alert: false, inform: true, alerts: [], informs: [cause]},
    },
  },
  {name: 'additional', overrides: {additionalCauses: [cause]}},
])('returns a fresh empty style when $name supplies content', ({overrides}) => {
  const props = makeProps(gallery(2), overrides)
  const first = maybeApplyGalleryOffsetStyles('meta', props),
    second = maybeApplyGalleryOffsetStyles('meta', props)
  expect(first).toEqual({})
  expect(second).toEqual({})
  expect(first).not.toBe(second)
})

test('reads input props once in original destructuring order even when the record is invalid', () => {
  const trace: string[] = []
  const props = {
    get post() {
      trace.push('post')
      return {record: {}}
    },
    get modui() {
      trace.push('modui')
      return {}
    },
    get additionalCauses() {
      trace.push('additional')
      return null
    },
  } as unknown as Props
  expect(maybeApplyGalleryOffsetStyles('meta', props)).toBeUndefined()
  expect(trace).toEqual(['post', 'modui', 'additional'])
  expect(mockGate).not.toHaveBeenCalled()
})
