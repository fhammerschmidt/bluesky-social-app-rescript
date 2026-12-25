import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  useContext as mockUseContext,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type UriString} from '@atproto/lex'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type Gif} from '#/features/gifPicker/types'
import {ExternalEmbedGif, ExternalEmbedLink} from './ExternalEmbed'
import {ExternalEmbedRemoveBtn} from './ExternalEmbedRemoveBtn'
const uri = 'https://example.com/article' as UriString
const media = {
  url: uri,
  dims: [300, 200] as [number, number],
  duration: 1,
  size: 100,
}
const gif: Gif = {
  id: 'gif',
  created: 1,
  hasaudio: false,
  media_formats: {preview: media, gif: media, tinygif: media},
  tags: [],
  title: 'GIF',
  content_description: '',
  itemurl: uri,
  hascaption: false,
  flags: '',
  url: uri,
}
type Data = Record<PropertyKey, unknown>
const mockQueryData = createContext<{data?: Data | null; error?: Error | null}>(
  {},
)
const mockFeature = createContext(false)
const mockClear = jest.fn()
const mockQueryLink = jest.fn((_uri: string) => {})
const mockQueryGif = jest.fn((_gif: Gif) => {})
const mockPost = jest.fn((_props: Data) => {})
const mockAtmosphere = jest.fn((_props: Data) => {})
const mockGetAtmosphere = jest.fn((_props: Data): Data | undefined => undefined)
const mockProvider = jest.fn((_uri: string): Data | undefined => undefined)
const mockStandard = jest.fn((_view: Data | undefined): boolean => false)
const mockAtCard = jest.fn((_props: Data) => {})
const mockStandardCard = jest.fn((_props: Data) => {})
const mockJoin = jest.fn((_props: Data) => {})
const mockFeed = jest.fn((_props: Data) => {})
const mockList = jest.fn((_props: Data) => {})
const mockStarter = jest.fn((_props: Data) => {})
const mockLoader = jest.fn((_props: Data) => {})
const mockButton = jest.fn((_props: Data) => {})
const mockFeatureEnabled = jest.fn((_flag: string) => {})
const mockTheme = {
  atoms: {
    text_contrast_high: {color: 'black'},
    border_contrast_medium: {borderColor: 'gray'},
    bg_contrast_25: {backgroundColor: 'white'},
    shadow_sm: {shadowOpacity: 0.5},
  },
  palette: {negative_400: 'red'},
}
jest.mock('#/alf', () => ({
  atoms: {
    absolute: {position: 'absolute'},
    z_50: {zIndex: 50},
    overflow_hidden: {overflow: 'hidden'},
    mt_0: {marginTop: 0},
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => {
    const enabled = mockUseContext(mockFeature)
    return {
      features: {
        AtmosphereScreenEnable: 'atmosphere',
        enabled: (flag: string) => {
          mockFeatureEnabled(flag)
          return enabled
        },
      },
    }
  },
}))
jest.mock('#/state/queries/resolveLink', () => ({
  useResolveLinkQuery: (uri: string) => {
    mockQueryLink(uri)
    return mockUseContext(mockQueryData)
  },
  useResolveGifQuery: (gif: Gif) => {
    mockQueryGif(gif)
    return mockUseContext(mockQueryData)
  },
}))
jest.mock('#/components/Post/Embed/ExternalEmbed/PostExternalEmbed', () => ({
  ExternalEmbed: (props: Data) => {
    mockPost(props)
    return mockCreateElement(MockView, {testID: 'post'})
  },
}))
jest.mock('#/components/atmosphere/AtmospherePostEmbed', () => ({
  getAtmospherePostEmbedContent: (props: Data) => mockGetAtmosphere(props),
  AtmospherePostEmbed: (props: Data) => {
    mockAtmosphere(props)
    return mockCreateElement(MockView, {testID: 'atmosphere'})
  },
}))
jest.mock('#/components/Post/Embed/AtCard/atCardProviders', () => ({
  getAtCardProvider: (uri: string) => mockProvider(uri),
}))
jest.mock(
  '#/components/Post/Embed/StandardSiteEmbed/standardSiteEmbedUtils',
  () => ({isStandardSiteEmbed: (view: Data | undefined) => mockStandard(view)}),
)
jest.mock('#/components/Post/Embed/AtCard/AtCard', () => ({
  AtCard: (props: Data) => {
    mockAtCard(props)
    return mockCreateElement(MockView, {testID: 'atcard'})
  },
}))
jest.mock(
  '#/components/Post/Embed/StandardSiteEmbed/StandardSiteEmbed',
  () => ({
    StandardSiteEmbed: (props: Data) => {
      mockStandardCard(props)
      return mockCreateElement(MockView, {testID: 'standard'})
    },
  }),
)
jest.mock('#/components/Post/Embed/JoinRequestEmbed', () => ({
  JoinRequestEmbed: (props: Data) => {
    mockJoin(props)
    return mockCreateElement(MockView, {testID: 'join'})
  },
}))
jest.mock('#/components/Post/Embed/FeedEmbed', () => ({
  ModeratedFeedEmbed: (props: Data) => {
    mockFeed(props)
    return mockCreateElement(MockView, {testID: 'feed'})
  },
}))
jest.mock('#/components/Post/Embed/ListEmbed', () => ({
  ModeratedListEmbed: (props: Data) => {
    mockList(props)
    return mockCreateElement(MockView, {testID: 'list'})
  },
}))
jest.mock('#/components/StarterPack/StarterPackCard', () => ({
  Embed: (props: Data) => {
    mockStarter(props)
    return mockCreateElement(MockView, {testID: 'starter'})
  },
}))
jest.mock('#/components/Loader', () => ({
  Loader: (props: Data) => {
    mockLoader(props)
    return mockCreateElement(MockView, {testID: 'loading'})
  },
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Button', () => ({
  Button: (props: PropsWithChildren<{label: string; onPress: () => void}>) => {
    mockButton(props)
    return mockCreateElement(
      MockPressable,
      {accessibilityLabel: props.label, onPress: props.onPress},
      props.children,
    )
  },
  ButtonIcon: () => null,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(
  children: React.ReactNode,
  data?: Data | null,
  error?: Error | null,
  feature = false,
) {
  return (
    <I18nProvider i18n={i18n}>
      <mockQueryData.Provider value={{data, error}}>
        <mockFeature.Provider value={feature}>{children}</mockFeature.Provider>
      </mockQueryData.Provider>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockGetAtmosphere.mockReturnValue(undefined)
  mockProvider.mockReturnValue(undefined)
  mockStandard.mockReturnValue(false)
  i18n.activate('en')
})
const link = (
  <ExternalEmbedLink uri={uri} hasQuote={false} onRemove={mockClear} />
)
const gifPreview = <ExternalEmbedGif gif={gif} onRemove={mockClear} />
const external = (extra: Data = {}) => ({
  type: 'external',
  uri: 'https://canonical.example/article',
  title: 'title',
  description: 'description',
  thumb: undefined,
  ...extra,
})

it('keeps GIF query identity, dimensions, loading/error priority and nullish link info', async () => {
  const r = await renderAsync(wrap(gifPreview))
  expect(mockQueryGif.mock.lastCall?.[0]).toBe(gif)
  expect(mockLoader).toHaveBeenLastCalledWith({size: 'xl'})
  expect(
    r
      .UNSAFE_getAllByType(MockView)
      .some(x =>
        (JSON.stringify(x.props.style) ?? ' ').includes('"aspectRatio":1.5'),
      ),
  ).toBe(true)
  await r.rerenderAsync(
    wrap(
      <ExternalEmbedGif
        gif={{
          ...gif,
          media_formats: {...gif.media_formats, gif: {...media, dims: [0, 0]}},
        }}
        onRemove={mockClear}
      />,
    ),
  )
  expect(
    r
      .UNSAFE_getAllByType(MockView)
      .some(x =>
        (JSON.stringify(x.props.style) ?? ' ').includes(
          `"aspectRatio":${16 / 9}`,
        ),
      ),
  ).toBe(true)
  await r.rerenderAsync(wrap(gifPreview, null, new Error('offline')))
  expect(r.getByText(gif.url)).toBeTruthy()
  expect(r.getByText('offline')).toBeTruthy()
  expect(r.queryByTestId('loading')).toBeNull()
  await r.rerenderAsync(
    wrap(
      gifPreview,
      external({
        title: null,
        description: null,
        thumb: {source: {path: 'thumb'}},
      }),
      new Error('ignored'),
    ),
  )
  expect(mockPost).toHaveBeenLastCalledWith({
    link: {
      title: 'https://canonical.example/article',
      uri: 'https://canonical.example/article',
      description: '',
      thumb: 'thumb',
    },
    hideAlt: true,
  })
  expect(r.queryByText('ignored')).toBeNull()
  await r.rerenderAsync(
    wrap(gifPreview, external({title: '', description: '', thumb: null})),
  )
  expect(mockPost).toHaveBeenLastCalledWith({
    link: {
      title: '',
      uri: 'https://canonical.example/article',
      description: '',
      thumb: undefined,
    },
    hideAlt: true,
  })
  fireEvent.press(r.getByLabelText('Remove attachment'))
  expect(mockClear).toHaveBeenCalledTimes(1)
})

it('preserves Atmosphere priority, standard/provider card selection, native spread and thumb fallbacks', async () => {
  const content = {type: 'article', view: {id: 1}}
  const payload = {data: 'actual hydrated record'}
  mockGetAtmosphere.mockReturnValueOnce(content)
  const r = await renderAsync(
    wrap(
      link,
      external({
        title: '',
        thumb: {source: {path: 'opengraph'}},
        data: payload,
      }),
      null,
      true,
    ),
  )
  expect(mockFeatureEnabled).toHaveBeenCalledWith('atmosphere')
  expect(
    Object.keys(mockGetAtmosphere.mock.lastCall?.[0]?.external as Data),
  ).toEqual(['uri', 'title', 'description', 'thumb'])
  expect(mockGetAtmosphere.mock.lastCall?.[0]).toEqual({
    external: {uri, title: uri, description: 'description', thumb: 'opengraph'},
    data: payload,
  })
  expect(mockAtmosphere.mock.lastCall?.[0]?.content).toBe(content)
  expect(mockProvider).not.toHaveBeenCalled()
  const symbol = Symbol('additional')
  const extra = {k: 1}
  const getter = jest.fn(() => extra)
  const getTitle = jest.fn(() => 'record title')
  const getFallbackTitle = jest.fn(() => 'fallback')
  const view = {
    get title() {
      return getTitle()
    },
    description: 'record description',
    thumb: 'record thumb',
    hidden: undefined,
    [symbol]: extra,
    get extra() {
      return getter()
    },
  }
  Object.defineProperty(view, 'notEnumerable', {
    value: 'hidden',
    enumerable: false,
  })
  mockStandard.mockReturnValue(true)
  await r.rerenderAsync(
    wrap(
      link,
      Object.defineProperty(
        external({
          authorDid: 'did:plc:author',
          thumb: {source: {path: 'opengraph'}},
          view: {external: view},
        }),
        'title',
        {get: getFallbackTitle, enumerable: true},
      ),
    ),
  )
  const standard = mockStandardCard.mock.lastCall?.[0]
  expect(mockStandard.mock.lastCall?.[0]).toBe(view)
  expect(standard).toMatchObject({
    preview: true,
    authorDid: 'did:plc:author',
    view: {
      title: 'record title',
      description: 'record description',
      uri,
      thumb: 'opengraph',
      extra,
    },
  })
  const passed = standard?.view as Data
  expect(passed[symbol]).toBe(extra)
  expect(passed.extra).toBe(extra)
  expect(Object.hasOwn(passed, 'hidden')).toBe(true)
  expect(Object.hasOwn(passed, 'notEnumerable')).toBe(false)
  expect(getter).toHaveBeenCalledTimes(1)
  expect(getTitle).toHaveBeenCalledTimes(2)
  expect(getFallbackTitle).not.toHaveBeenCalled()
  mockProvider.mockReturnValue({name: 'provider'})
  await r.rerenderAsync(
    wrap(
      link,
      external({
        title: '',
        description: 'fallback',
        thumb: {source: {path: ''}},
        view: {external: {title: '', description: '', thumb: 'record'}},
      }),
    ),
  )
  expect(mockAtCard.mock.lastCall?.[0]).toMatchObject({
    view: {title: uri, description: 'fallback', thumb: 'record'},
  })
  mockStandard.mockReturnValue(false)
  mockProvider.mockReturnValue(undefined)
  await r.rerenderAsync(wrap(link, external({title: '', thumb: undefined})))
  expect(mockPost.mock.lastCall?.[0]).toEqual({
    link: {title: uri, uri, description: 'description', thumb: undefined},
    hideAlt: true,
  })
  expect(r.queryByTestId('atcard')).toBeNull()
})

it('preserves chat/feed/list/starter-pack dispatch, record quote exclusion, and ordinary errors', async () => {
  const r = await renderAsync(wrap(link, undefined, new Error('offline')))
  expect(mockQueryLink).toHaveBeenLastCalledWith(uri)
  expect(r.getByText('offline')).toBeTruthy()
  const invite = {title: 'group'}
  await r.rerenderAsync(
    wrap(link, {type: 'chat-invite', code: 'invite', view: invite}),
  )
  expect(mockJoin.mock.lastCall?.[0]?.preview).toBe(invite)
  expect(mockJoin.mock.lastCall?.[0]?.code).toBe('invite')
  const symbol = Symbol('view')
  const raw = {marker: 1}
  const view = {$type: 'future', ...raw, [symbol]: raw}
  await r.rerenderAsync(wrap(link, {type: 'record', kind: 'feed', view}))
  expect(mockFeed.mock.lastCall?.[0]).toEqual({embed: {type: 'feed', view}})
  const list = {uri: 'list', [symbol]: raw}
  await r.rerenderAsync(wrap(link, {type: 'record', kind: 'list', view: list}))
  expect(mockList.mock.lastCall?.[0]).toEqual({
    embed: {
      type: 'list',
      view: {$type: 'app.bsky.graph.defs#listView', ...list},
    },
  })
  const starter = {id: 'starter'}
  await r.rerenderAsync(
    wrap(link, {type: 'record', kind: 'starter-pack', view: starter}),
  )
  expect(mockStarter.mock.lastCall?.[0]?.starterPack).toBe(starter)
  await r.rerenderAsync(
    wrap(<ExternalEmbedLink uri={uri} hasQuote onRemove={mockClear} />, {
      type: 'record',
      kind: 'feed',
      view,
    }),
  )
  expect(r.toJSON()).toBeNull()
  await r.rerenderAsync(wrap(link, {type: 'record', kind: 'post', view}))
  expect(r.getByTestId('loading')).toBeTruthy()
  expect(mockLoader).toHaveBeenLastCalledWith({size: 'xl'})
})

it('preserves attachment removal label, raw callback, native style and German translation', async () => {
  const style = {marginLeft: 2}
  const r = await renderAsync(
    wrap(<ExternalEmbedRemoveBtn onRemove={mockClear} style={style} />),
  )
  expect(mockButton.mock.lastCall?.[0]).toMatchObject({
    label: 'Remove attachment',
    size: 'small',
    variant: 'solid',
    color: 'secondary',
    shape: 'round',
    style: [mockTheme.atoms.shadow_sm],
  })
  expect(mockButton.mock.lastCall?.[0]?.onPress).toBe(mockClear)
  expect(
    r
      .UNSAFE_getAllByType(MockView)
      .some(x => Array.isArray(x.props.style) && x.props.style.includes(style)),
  ).toBe(true)
  fireEvent.press(r.getByLabelText('Remove attachment'))
  expect(mockClear).toHaveBeenCalledTimes(1)
  await r.unmountAsync()
  act(() => i18n.activate('de'))
  const localized = await renderAsync(
    wrap(<ExternalEmbedRemoveBtn onRemove={mockClear} />),
  )
  expect(localized.getByLabelText('Anhang entfernen')).toBeTruthy()
})
