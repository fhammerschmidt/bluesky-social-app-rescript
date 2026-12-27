import {type ComponentType, type ReactNode} from 'react'
import {ModerationDecision, type ModerationOpts} from '@bsky/sdk/moderation'
import {render, screen} from '@testing-library/react-native'

import {type app} from '#/lexicons'
import {type Embed} from '#/types/bsky/post'
import {MediaEmbed} from './PostMediaEmbed'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockHydrated = jest.fn<unknown, [unknown]>()
const mockProvider = jest.fn<unknown, [string]>()
const mockCreator = jest.fn<unknown, [unknown, string]>()
let mockEnabled = true
let mockOpts: ModerationOpts | undefined
const link: app.bsky.embed.external.ViewExternal = {
  uri: 'https://example.test/article',
  title: 'Article',
  description: 'Description',
}
const external = (uri = link.uri): Extract<Embed, {type: 'link'}> => ({
  type: 'link',
  view: {external: {...link, uri}, $type: 'app.bsky.embed.external#view'},
})
const post = {
  uri: 'at://did:plc:owner/app.bsky.feed.post/abc',
  record: {opaque: Symbol('record')},
} as unknown as app.bsky.feed.defs.PostView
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
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View: Host} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(Host, {testID: kind}, props.children)
  }
}
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    features: {
      AtmosphereScreenEnable: 'atmosphere',
      enabled: () => mockEnabled,
    },
  }),
}))
jest.mock('#/alf', () => ({atoms: {mt_sm: {marginTop: 8}}}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('#/components/moderation/ContentHider', () => ({
  ContentHider: mockComponent('hider'),
}))
jest.mock('./ImageEmbed', () => ({ImageEmbed: mockComponent('image')}))
jest.mock('./VideoEmbed/VideoEmbed', () => ({
  VideoEmbed: mockComponent('video'),
}))
jest.mock('./ChatInviteEmbed', () => ({ChatInviteEmbed: mockComponent('chat')}))
jest.mock('./ExternalEmbed/PostExternalEmbed', () => {
  const ExternalEmbed = mockComponent('external')
  return {ExternalEmbed, make: ExternalEmbed}
})
jest.mock('./AtCard/AtCard', () => ({AtCard: mockComponent('at')}))
jest.mock('./AtCard/atCardProviders', () => ({
  getAtCardProvider: (uri: string) => mockProvider(uri),
}))
jest.mock('./StandardSiteEmbed/StandardSiteEmbed', () => ({
  StandardSiteEmbed: mockComponent('standard'),
}))
jest.mock('#/lib/atCardCreator', () => ({
  getEmbedCreator: (record: unknown, uri: string) => mockCreator(record, uri),
}))
jest.mock('#/components/atmosphere/AtmospherePostEmbed', () => ({
  getAtmospherePostEmbedContent: (view: unknown) => mockHydrated(view),
  AtmospherePostEmbed: mockComponent('hydrated'),
}))
function captured(kind: string) {
  const entry = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(entry).toBeDefined()
  return entry![1]
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEnabled = true
  mockOpts = undefined
  mockHydrated.mockReturnValue(undefined)
  mockProvider.mockReturnValue(undefined)
  mockCreator.mockReturnValue(undefined)
})
test.each(['images', 'gallery'] as const)(
  'forwards normalized %s identity and open rest into image child',
  type => {
    const embed: Embed =
      type === 'images'
        ? {type, view: {$type: 'app.bsky.embed.images#view', images: []}}
        : {type, view: {$type: 'app.bsky.embed.gallery#view', items: []}}
    const moderation = new ModerationDecision()
    const ui = jest.spyOn(moderation, 'ui')
    const onOpen = jest.fn()
    const extra = {feedDescriptor: 'feed', custom: {opaque: Symbol('extra')}}
    render(
      <MediaEmbed
        embed={embed}
        moderation={moderation}
        post={post}
        onOpen={onOpen}
        {...extra}
      />,
    )
    expect(ui).toHaveBeenCalledWith('contentMedia')
    const image = captured('image')
    expect(image.embed).toBe(embed)
    expect(image.post).toBe(post)
    expect(image.onOpen).toBe(onOpen)
    expect(image.moderation).toBe(moderation)
    expect(image.custom).toBe(extra.custom)
    expect(captured('hider').activeStyle).toEqual([{marginTop: 8}])
  },
)
test('video receives exact view and owning post, not image/link rest', () => {
  const embed: Extract<Embed, {type: 'video'}> = {
    type: 'video',
    view: {
      $type: 'app.bsky.embed.video#view',
      cid: 'bafyreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku',
      playlist: 'https://example.test/demo.m3u8',
    },
  }
  render(<MediaEmbed embed={embed} post={post} feedDescriptor="feed" />)
  expect(captured('video')).toStrictEqual({embed: embed.view, post})
  expect(captured('video').embed).toBe(embed.view)
  expect(screen.queryByTestId('image')).toBeNull()
})
test('ordinary external and chat dispatch preserve callback, style and raw external view', () => {
  const embed = external()
  const onOpen = jest.fn()
  const style = {marginTop: 12}
  const v = render(
    <MediaEmbed embed={embed} post={post} onOpen={onOpen} style={style} />,
  )
  expect(captured('external')).toStrictEqual({
    link: embed.view.external,
    onOpen,
    post,
    style: [{marginTop: 8}, style],
  })
  expect(captured('external').link).toBe(embed.view.external)
  const actualChat = external('https://bsky.app/chat/abc1234')
  v.rerender(<MediaEmbed embed={actualChat} onOpen={onOpen} style={style} />)
  expect(screen.queryByTestId('external')).toBeNull()
  expect(captured('chat')).toStrictEqual({
    code: 'abc1234',
    link: actualChat.view.external,
    onOpen,
    style,
  })
})
test('hydrated priority evaluates the original view object and preserves open rest', () => {
  const embed = external()
  const content = {type: 'article', view: {opaque: Symbol('hydrated')}}
  const extra = {custom: {opaque: Symbol('extra')}}
  mockHydrated.mockReturnValue(content)
  mockProvider.mockReturnValue({name: 'At'})
  render(<MediaEmbed embed={embed} post={post} {...extra} />)
  expect(mockHydrated).toHaveBeenCalledTimes(1)
  expect(mockHydrated.mock.calls[0][0]).toBe(embed.view)
  expect(mockProvider).not.toHaveBeenCalled()
  expect(captured('hydrated').content).toBe(content)
  expect(captured('hydrated').custom).toBe(extra.custom)
  expect(captured('hydrated').external).toBe(embed.view.external)
})
test('AT-aware rich card retains original author lookup, native merged UI and link identity', () => {
  const embed = external()
  const onOpen = jest.fn()
  const style = {marginTop: 20}
  mockEnabled = false
  mockProvider.mockReturnValue({name: 'At'})
  mockCreator.mockReturnValue('did:plc:publisher')
  mockOpts = opts
  render(<MediaEmbed embed={embed} post={post} onOpen={onOpen} style={style} />)
  expect(mockHydrated).not.toHaveBeenCalled()
  expect(mockCreator).toHaveBeenCalledWith(post.record, link.uri)
  expect(captured('at')).toStrictEqual({
    view: embed.view.external,
    authorDid: 'did:plc:publisher',
    onEmbedInteractionCallback: onOpen,
    style: [{marginTop: 8}, style],
  })
  expect(captured('hider').modui).toMatchObject({filter: false, blur: false})
})

test('standard-site fallback remains behind AT provider and before chat', () => {
  const embed = external('https://bsky.app/chat/abc1234')
  const rich: Extract<Embed, {type: 'link'}> = {
    ...embed,
    view: {
      ...embed.view,
      external: {
        ...embed.view.external,
        associatedRefs: [
          {
            uri: 'at://did:plc:owner/site.standard.document/abc',
            cid: 'bafyreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku',
          },
        ],
      },
    },
  }
  render(<MediaEmbed embed={rich} />)
  expect(screen.getByTestId('standard')).toBeTruthy()
  expect(screen.queryByTestId('chat')).toBeNull()
  expect(captured('standard').view).toBe(rich.view.external)
})
