import {type ComponentType, type ReactNode} from 'react'
import {View} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {type EmbedPlayerSource} from '#/lib/strings/embedPlayer'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {Divider} from '#/components/Divider'
import {type app} from '#/lexicons'
import {ExternalEmbed} from './PostExternalEmbed'

type Captured = Record<string, unknown> & {children?: ReactNode}
type Prefs =
  Partial<Record<EmbedPlayerSource, 'show' | 'hide'>> | null | undefined
const mockCapture = jest.fn<void, [string, Captured]>()
const mockOrder: string[] = []
let mockNative = true
let mockHover = false
let mockPressed = false
const mockStyle = {paddingTop: 27}
const mockPost = {
  opaque: Symbol('post'),
} as unknown as app.bsky.feed.defs.PostView

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/state/preferences/PreferenceProviders', () => {
  const {createContext, useContext} =
    jest.requireActual<typeof import('react')>('react')
  const Context = createContext<Prefs>(undefined)
  return {
    useExternalEmbedsPrefs: () => useContext(Context),
    PrefsProvider: Context.Provider,
  }
})
const {PrefsProvider} = jest.requireMock<{
  PrefsProvider: ComponentType<{value: Prefs; children: ReactNode}>
}>('#/state/preferences/PreferenceProviders')
jest.mock('#/lib/haptics/Haptics', () => ({
  useHaptics: () => ({
    tap: () => mockOrder.push('tap'),
    longPress: () => mockOrder.push('longPress'),
  }),
}))
jest.mock('#/lib/sharing', () => ({
  shareUrl: (url: string) => {
    mockOrder.push(url)
    return Promise.resolve()
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {
      bg: {backgroundColor: 'pressed'},
      border_contrast_low: {borderColor: 'low'},
      border_contrast_high: {borderColor: 'high'},
      text_contrast_low: {color: 'low'},
      text_contrast_medium: {color: 'medium'},
      text_contrast_high: {color: 'high'},
    },
  }),
}))
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View: Host} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(Host, {testID: kind}, props.children)
  }
}
jest.mock('expo-image', () => ({Image: mockComponent('image')}))
jest.mock('./ExternalGif', () => {
  const ExternalGif = mockComponent('external-gif')
  return {ExternalGif, make: ExternalGif}
})
jest.mock('./ExternalPlayer', () => {
  const ExternalPlayer = mockComponent('player')
  return {ExternalPlayer, make: ExternalPlayer}
})
jest.mock('./Gif', () => {
  const GifEmbed = mockComponent('gif')
  return {GifEmbed, make: GifEmbed}
})
jest.mock('#/components/icons/SvgIconEarth', () => ({
  Earth_Stroke2_Corner0_Rounded: mockComponent('globe'),
}))
jest.mock('#/components/icons/SvgIconGlobe', () =>
  jest.requireMock('#/components/icons/SvgIconEarth'),
)
jest.mock('#/components/Typography', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {Text: Host} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Text: (props: Captured) => {
      mockCapture('text', props)
      return createElement(Host, {}, props.children)
    },
  }
})
jest.mock('#/components/Link', () => ({
  Link: (
    props: Omit<Captured, 'children'> & {
      children: (interaction: {hovered: boolean; pressed: boolean}) => ReactNode
    },
  ) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View: Host} =
      jest.requireActual<typeof import('react-native')>('react-native')
    mockCapture('link', {...props, children: undefined})
    return createElement(
      Host,
      {testID: 'link'},
      props.children({hovered: mockHover, pressed: mockPressed}),
    )
  },
}))

const link: app.bsky.embed.external.ViewExternal = {
  uri: 'https://example.test/article',
  title: 'Article',
  description: 'Description',
}
const video: app.bsky.embed.external.ViewExternal = {
  ...link,
  uri: 'https://www.youtube.com/watch?v=example',
  thumb: 'https://example.test/thumb.png',
}
const tenor: app.bsky.embed.external.ViewExternal = {
  ...video,
  uri: 'https://media.tenor.com/abcAAAAC/f.gif?hh=200&ww=300',
}
function provider(children: ReactNode, prefs?: Prefs, locale = 'en') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return (
    <I18nProvider i18n={i18n}>
      <PrefsProvider value={prefs}>{children}</PrefsProvider>
    </I18nProvider>
  )
}
function captured(kind: string) {
  const call = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(call).toBeDefined()
  return call![1]
}
beforeEach(() => {
  jest.clearAllMocks()
  mockOrder.length = 0
  mockNative = true
  mockHover = false
  mockPressed = false
})
test('plain link preserves proxy and peek, thumbnail props, interaction styles and haptic/open order', () => {
  mockHover = true
  mockPressed = true
  const onOpen = () => {
    mockOrder.push('open')
  }
  const thumb = 'https://example.test/thumb.png'
  const v = render(
    provider(
      <ExternalEmbed
        link={{...link, thumb}}
        style={mockStyle}
        onOpen={onOpen}
      />,
    ),
  )
  expect(captured('link')).toMatchObject({
    label: 'Article',
    to: link.uri,
    shouldProxy: true,
    peek: true,
    style: [{rounded_md: true}],
  })
  expect(captured('image')).toStrictEqual({
    style: [{aspect_card: true}],
    source: {uri: thumb},
    accessibilityIgnoresInvertColors: true,
    loading: 'lazy',
    useAppleWebpCodec: true,
  })
  const root = v
    .UNSAFE_getAllByType(View)
    .find(
      node => Array.isArray(node.props.style) && node.props.style.length === 9,
    )
  expect(root?.props.style).toStrictEqual([
    {transition_color: true},
    {flex_col: true},
    {rounded_md: true},
    {overflow_hidden: true},
    {w_full: true},
    {border: true},
    {backgroundColor: 'pressed'},
    mockStyle,
    {borderColor: 'high'},
  ])
  expect(
    mockCapture.mock.calls
      .filter(([kind]) => kind === 'text')
      .map(([, props]) => [props.children, props.numberOfLines]),
  ).toEqual([
    ['Article', 3],
    ['Description', 2],
    ['example.test', 1],
  ])
  act(captured('link').onPress as () => void)
  act(captured('link').onLongPress as () => void)
  expect(mockOrder).toEqual(['tap', 'open', 'longPress', link.uri])
})
test('no thumbnail, web, fallback label and description', () => {
  mockNative = false
  const emptyTitle = {...link, title: ''}
  render(provider(<ExternalEmbed link={emptyTitle} />, undefined, 'de'))
  expect(captured('link').label).toBe('Link zu example.test öffnen')
  expect(captured('link').onLongPress).toBeUndefined()
  expect(screen.queryByTestId('image')).toBeNull()
  expect(
    mockCapture.mock.calls
      .filter(([kind]) => kind === 'text')
      .map(([, props]) => [props.children, props.numberOfLines]),
  ).toEqual([
    [link.uri, 3],
    ['Description', 4],
    ['example.test', 1],
  ])
  act(captured('link').onPress as () => void)
  expect(mockOrder).toEqual(['tap'])
})
test('recognized provider obeys real preferences, retaining link/post identity', () => {
  const v = render(
    provider(<ExternalEmbed link={video} post={mockPost} />, {youtube: 'hide'}),
  )
  expect(screen.queryByTestId('player')).toBeNull()
  expect(screen.getByTestId('image')).toBeTruthy()
  v.rerender(
    provider(<ExternalEmbed link={video} post={mockPost} />, {youtube: 'show'}),
  )
  expect(screen.queryByTestId('image')).toBeNull()
  expect(captured('player').link).toBe(video)
  expect(captured('player').post).toBe(mockPost)
  expect(captured('player').params).toMatchObject({
    type: 'youtube_video',
    source: 'youtube',
  })
})
test.each([
  ['Alt: preferred', 'preferred', true],
  ['ALT: provider', 'provider', false],
])(
  'exempt Tenor render with %s preserves alt and raw style',
  (description, altText, isPreferredAltText) => {
    const v = render(
      provider(
        <ExternalEmbed
          link={{...tenor, description}}
          hideAlt
          style={mockStyle}
        />,
        {tenor: 'hide'},
      ),
    )
    expect(screen.queryByTestId('link')).toBeNull()
    const gif = captured('gif')
    expect(gif).toMatchObject({
      thumb: tenor.thumb,
      altText,
      isPreferredAltText,
      hideAlt: true,
      params: {type: 'tenor_gif', dimensions: {height: 200, width: 300}},
    })
    expect(
      v.UNSAFE_getAllByType(View).some(node => node.props.style === mockStyle),
    ).toBe(true)
  },
)
test('GIPHY uses external GIF branch and hides title', () => {
  const gifLink: app.bsky.embed.external.ViewExternal = {
    ...link,
    uri: 'https://giphy.com/gifs/demo-abc',
  }
  render(provider(<ExternalEmbed link={gifLink} />))
  expect(captured('external-gif').link).toBe(gifLink)
  expect(captured('external-gif').params).toMatchObject({
    type: 'giphy_gif',
    source: 'giphy',
  })
  expect(screen.queryByTestId('player')).toBeNull()
  expect(
    mockCapture.mock.calls
      .filter(([kind]) => kind === 'text')
      .map(([, props]) => props.children),
  ).not.toContain('Article')
})
test('Divider preserves geometry and final optional style position', () => {
  const v = render(<Divider />)
  expect(v.UNSAFE_getByType(View).props.style).toStrictEqual([
    {w_full: true},
    {border_t: true},
    {borderColor: 'low'},
    undefined,
  ])
  v.rerender(<Divider style={mockStyle} />)
  expect(v.UNSAFE_getByType(View).props.style).toStrictEqual([
    {w_full: true},
    {border_t: true},
    {borderColor: 'low'},
    mockStyle,
  ])
})
