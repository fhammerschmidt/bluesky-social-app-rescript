import {type ComponentType, type ReactElement, type ReactNode} from 'react'
import {type $Typed} from '@atproto/lex'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {type RichText} from '@bsky/sdk/richtext'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, render, screen} from '@testing-library/react-native'

import {type app} from '#/lexicons'
import {type EmbedType} from '#/types/bsky/post'
import * as actual from './PostEmbed'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
let mockActive = false
let mockHasNumber = true
let mockAccount: {did: string} | null | undefined
let mockOpts: ModerationOpts | undefined
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(View, {testID: kind}, props.children)
  }
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {
      border_contrast_low: {borderColor: 'low'},
      border_contrast_high: {borderColor: 'high'},
      text_contrast_medium: {color: 'medium'},
    },
  }),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (p: {handle: string}, ...parts: string[]) =>
    '/profile/' + p.handle + '/' + parts.join('/'),
}))
jest.mock('#/state/queries/profile', () =>
  jest.requireActual('#/state/queries/unstableProfileCache'),
)
jest.mock('#/view/com/util/LegacyLink', () => ({Link: mockComponent('link')}))
jest.mock('#/view/com/util/PostMeta', () => {
  const PostMeta = mockComponent('meta')
  return {PostMeta, make: PostMeta}
})
jest.mock('#/screens/PostThread/components/ThreadItemPostNumber', () => ({
  ThreadItemPostNumber: mockComponent('number'),
  POST_NUMBER_INLINE_OFFSET: 14,
  useHasThreadItemPostNumber: () => mockHasNumber,
}))
jest.mock('#/components/images/Gallery/ImageGallery', () => ({
  GalleryBleed: mockComponent('gallery'),
}))
jest.mock('#/components/moderation/ContentHider', () => ({
  ContentHider: (
    props: Captured & {children: (p: {active: boolean}) => ReactNode},
  ) => {
    mockCapture('hider', props)
    return props.children({active: mockActive})
  },
}))
jest.mock('#/components/moderation/PostAlerts', () => ({
  PostAlerts: mockComponent('alerts'),
}))
jest.mock(
  '#/components/moderation/ReportDialog/ReportDialogMetadataContext',
  () => ({Provider: mockComponent('report')}),
)
jest.mock('#/components/RichText', () => ({RichText: mockComponent('rich')}))
jest.mock('#/components/StarterPack/StarterPackCard', () => ({
  Embed: mockComponent('starter'),
}))
jest.mock('#/components/SubtleHover', () => ({
  SubtleHover: mockComponent('hover'),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('./PostPlaceholder', () => ({
  PostPlaceholder:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('./PostMediaEmbed', () => ({MediaEmbed: mockComponent('media')}))
jest.mock('./FeedEmbed', () => ({ModeratedFeedEmbed: mockComponent('feed')}))
jest.mock('./ListEmbed', () => ({ModeratedListEmbed: mockComponent('list')}))
function captured(kind: string) {
  const found = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(found).toBeDefined()
  return found![1]
}
const author = {did: 'did:plc:owner', handle: 'owner.test'} as const
const uri = 'at://did:plc:owner/app.bsky.feed.post/abc'
const cid = 'bafyreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku'
const indexedAt = '2020-01-01T00:00:00.000Z'
const symbol = Symbol('extension')
const media = {
  $type: 'app.bsky.embed.external#view',
  external: {
    uri: 'https://example.test',
    title: 'Title',
    description: 'Description',
  },
} as const
const value = {
  $type: 'app.bsky.feed.post',
  text: 'Quote text',
  createdAt: indexedAt,
}
const view = {
  $type: 'app.bsky.embed.record#viewRecord',
  uri,
  cid,
  author,
  value,
  indexedAt,
  embeds: [media],
  editedAt: indexedAt,
  ...{[symbol]: 'native extension', extra: {field: true}},
} satisfies $Typed<app.bsky.embed.record.ViewRecord>
const embed = {type: 'post', view} satisfies EmbedType<'post'>
const raw = ($record: unknown) =>
  ({
    $type: 'app.bsky.embed.record#view',
    record: $record,
  }) as unknown as app.bsky.feed.defs.PostView['embed']
const opts: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let client: QueryClient
function context(child: ReactNode) {
  return (
    <I18nProvider i18n={i18n}>
      <QueryClientProvider client={client}>{child}</QueryClientProvider>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockActive = false
  mockHasNumber = true
  mockAccount = undefined
  mockOpts = undefined
  client = new QueryClient()
  i18n.loadAndActivate({locale: 'en', messages: {}})
})
afterEach(() => client.clear())
describe('quote dispatch', () => {
  const {Embed, QuoteEmbed, PostDetachedEmbed, PostEmbedViewContext} = actual
  test('quote retains the full raw view, nested media attribution, memo and cache-before-open', () => {
    mockOpts = opts
    const onOpen = jest.fn(() =>
      expect(
        client.getQueryData(['unstableProfileViewCache', author.did]),
      ).toBe(author),
    )
    const result = render(context(<QuoteEmbed embed={embed} onOpen={onOpen} />))
    const quote = captured('alerts').post as typeof view & {
      record: unknown
      embed: unknown
    }
    expect(quote).toEqual({
      ...view,
      $type: 'app.bsky.feed.defs#postView',
      record: value,
      embed: media,
    })
    expect(quote[symbol]).toBe('native extension')
    expect(quote.author).toBe(author)
    expect(quote.record).toBe(value)
    expect(captured('media').post).toBe(quote)
    expect((captured('rich').value as RichText).text).toBe(value.text)
    expect(
      (captured('rich').suffix as ReactElement<{value: unknown}>).props.value,
    ).toBe(view)
    expect(captured('rich').suffixOffset).toBe(14)
    expect(captured('link').href).toBe('/profile/owner.test/post/abc')
    expect(captured('link').title).toBe('Post by owner.test')
    act(() => {
      ;(captured('link').onBeforePress as () => void)()
    })
    expect(onOpen).toHaveBeenCalledTimes(1)
    expect(
      client.getQueryData(['unstableProfileViewCache', author.handle]),
    ).toBe(author)
    result.rerender(
      context(
        <QuoteEmbed embed={embed} onOpen={onOpen} style={{padding: 2}} />,
      ),
    )
    expect(captured('alerts').post).toBe(quote)
  })
  test('nested quote gate, chat spacing, active hider and link-disabled behavior', () => {
    render(context(<Embed embed={raw(view)} isWithinQuote />))
    expect(mockCapture).not.toHaveBeenCalledWith('meta', expect.anything())
    const result = render(
      context(
        <Embed
          embed={raw(view)}
          isWithinQuote
          allowNestedQuotes
          viewContext={PostEmbedViewContext.ChatMessage}
        />,
      ),
    )
    expect(captured('media').allowNestedQuotes).toBe(false)
    expect(captured('media').viewContext).toBe(PostEmbedViewContext.ChatMessage)
    expect(captured('hover').hover).toBe(false)
    act(() => {
      ;(captured('link').onPressIn as () => void)()
    })
    expect(captured('hover').hover).toBe(true)
    result.unmount()
    mockCapture.mockClear()
    mockActive = true
    render(context(<QuoteEmbed embed={embed} linkDisabled />))
    expect(mockCapture).not.toHaveBeenCalledWith('hover', expect.anything())
    expect(mockCapture).not.toHaveBeenCalledWith('link', expect.anything())
    expect(captured('meta').linkDisabled).toBe(true)
  })
  test('edited CID notice requires timestamp and a pinned different version', () => {
    const postWith = (quotedCid: string, withMedia = false) =>
      ({
        record: {
          $type: 'app.bsky.feed.post',
          embed: withMedia
            ? {
                $type: 'app.bsky.embed.recordWithMedia',
                record: {record: {cid: quotedCid}},
              }
            : {$type: 'app.bsky.embed.record', record: {cid: quotedCid}},
        },
      }) as unknown as app.bsky.feed.defs.PostView
    const result = render(
      context(<QuoteEmbed embed={embed} post={postWith('different')} />),
    )
    expect(screen.getByText('Post was edited after being quoted')).toBeTruthy()
    result.rerender(context(<QuoteEmbed embed={embed} post={postWith(cid)} />))
    expect(screen.queryByText('Post was edited after being quoted')).toBeNull()
    result.rerender(
      context(<QuoteEmbed embed={embed} post={postWith('different', true)} />),
    )
    expect(screen.getByText('Post was edited after being quoted')).toBeTruthy()
    result.rerender(
      context(
        <QuoteEmbed
          embed={{...embed, view: {...view, editedAt: undefined}}}
          post={postWith('different')}
        />,
      ),
    )
    expect(screen.queryByText('Post was edited after being quoted')).toBeNull()
  })
  test('blank record takes non-inline number branch and missing/blocked/detached retain labels', () => {
    render(
      context(
        <QuoteEmbed
          embed={{...embed, view: {...view, value: {...value, text: '   '}}}}
        />,
      ),
    )
    expect(captured('number').inline).toBe(false)
    expect(mockCapture).not.toHaveBeenCalledWith('rich', expect.anything())
    const detached = {
      $type: 'app.bsky.embed.record#viewDetached',
      uri,
      detached: true,
    } as const
    render(
      context(
        <Embed
          embed={raw({
            $type: 'app.bsky.embed.record#viewNotFound',
            uri,
            notFound: true,
          })}
        />,
      ),
    )
    expect(screen.getByText('Deleted')).toBeTruthy()
    render(
      context(
        <Embed
          embed={raw({
            $type: 'app.bsky.embed.record#viewBlocked',
            uri,
            blocked: true,
            author,
          })}
        />,
      ),
    )
    expect(screen.getByText('Blocked')).toBeTruthy()
    mockAccount = null
    render(
      context(
        <PostDetachedEmbed embed={{type: 'post_detached', view: detached}} />,
      ),
    )
    expect(screen.getByText('Removed by author')).toBeTruthy()
    mockAccount = author
    render(
      context(
        <PostDetachedEmbed embed={{type: 'post_detached', view: detached}} />,
      ),
    )
    expect(screen.getByText('Removed by you')).toBeTruthy()
  })
  test('record siblings retain normalized raw object, enum identity and unknown fallback', () => {
    expect(PostEmbedViewContext).toBe(actual.PostEmbedViewContext)
    const feed = {
      $type: 'app.bsky.feed.defs#generatorView',
      uri: 'at://did:plc:owner/app.bsky.feed.generator/abc',
    }
    const list = {
      $type: 'app.bsky.graph.defs#listView',
      uri: 'at://did:plc:owner/app.bsky.graph.list/abc',
    }
    const bundle = render(
      context(<Embed embed={raw(feed)} feedDescriptor="f" />),
    )
    expect((captured('feed').embed as {view: unknown}).view).toBe(feed)
    expect(captured('feed').feedDescriptor).toBe('f')
    bundle.rerender(context(<Embed embed={raw(list)} feedDescriptor="f" />))
    expect((captured('list').embed as {view: unknown}).view).toBe(list)
    expect(captured('list').feedDescriptor).toBeUndefined()
    bundle.rerender(context(<Embed embed={raw({$type: 'future'})} />))
    expect(screen.queryByTestId('list')).toBeNull()
  })
})
