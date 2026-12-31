import {type ComponentType, type ReactNode} from 'react'
import {View} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {Attie_Filled_Corner0_Rounded as AttieIcon} from '#/components/icons/brands/SvgIconBrandsAttie'
import {type app} from '#/lexicons'
import {AtCard} from './AtCard'
import {getAtCardProvider} from './atCardProviders'

type Captured = Record<string, unknown> & {children?: ReactNode}
type Profile = {displayName?: string; handle: string; avatar?: string}
type QueryResult = {data?: Profile; isError: boolean}
type Queries = {author: QueryResult; attie: QueryResult}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockQuery = jest.fn<void, [string | undefined]>()
const mockOrder: string[] = []
let mockNative = true
let mockWide = true
let mockInteraction = {hovered: false, focused: false, pressed: false}
const mockAttieDid = 'did:plc:v7lt2fu7igydcjszoexxrvl2'
const authorDid = 'did:plc:owner'
const view: app.bsky.embed.external.ViewExternal = {
  uri: 'https://demo.attie.site/page',
  title: 'Article',
  description: 'Description',
  thumb: 'https://example.test/cover.png',
}
const author: Profile = {
  displayName: 'Author',
  handle: 'author.test',
  avatar: 'https://example.test/author.png',
}
const attie: Profile = {
  displayName: 'Attie account',
  handle: 'attie.test',
  avatar: 'https://example.test/attie.png',
}

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => {
  const {createContext, useContext} =
    jest.requireActual<typeof import('react')>('react')
  const Context = createContext<Queries>({
    author: {isError: false},
    attie: {isError: false},
  })
  return {
    QueryProvider: Context.Provider,
    useProfileQuery: ({did}: {did?: string}) => {
      mockQuery(did)
      const queries = useContext(Context)
      return did === mockAttieDid ? queries.attie : queries.author
    },
  }
})
const {QueryProvider} = jest.requireMock<{
  QueryProvider: ComponentType<{value: Queries; children: ReactNode}>
}>('#/state/queries/profile')
jest.mock('#/lib/haptics/Haptics', () => ({
  useHaptics: () => ({
    tap: () => {
      mockOrder.push('tap')
    },
    longPress: () => {
      mockOrder.push('longPress')
    },
  }),
}))
jest.mock('#/lib/sharing', () => ({
  shareUrl: (uri: string) => {
    mockOrder.push(uri)
    return Promise.resolve()
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useBreakpoints: () => ({gtPhone: mockWide}),
  useTheme: () => ({
    atoms: {
      border_contrast_low: {borderColor: 'low'},
      bg_contrast_25: {backgroundColor: 'active'},
      bg: {backgroundColor: 'normal'},
      text: {color: 'text'},
      text_contrast_medium: {color: 'medium'},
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
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: mockComponent('avatar'),
}))
jest.mock('#/components/icons/brands/SvgIconBrandsAttie', () => ({
  Attie_Filled_Corner0_Rounded: mockComponent('icon'),
}))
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
      children: (i: typeof mockInteraction) => ReactNode
    },
  ) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View: Host} =
      jest.requireActual<typeof import('react-native')>('react-native')
    mockCapture('link', {...props, children: undefined})
    return createElement(
      Host,
      {testID: 'atCard'},
      props.children(mockInteraction),
    )
  },
}))
function provider(children: ReactNode, queries: Queries, locale = 'en') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return (
    <I18nProvider i18n={i18n}>
      <QueryProvider value={queries}>{children}</QueryProvider>
    </I18nProvider>
  )
}
function captured(kind: string) {
  const entry = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(entry).toBeDefined()
  return entry![1]
}
beforeEach(() => {
  jest.clearAllMocks()
  mockOrder.length = 0
  mockNative = true
  mockWide = true
  mockInteraction = {hovered: false, focused: false, pressed: false}
})
test('provider returns exact stable branding object and icon references', () => {
  const provider = getAtCardProvider(view.uri)
  expect(provider).toMatchObject({
    name: 'Attie',
    backgroundColor: '#6338ff',
    hoverColor: '#552fe0',
  })
  expect(provider?.Icon).toBe(AttieIcon)
  expect(provider?.CtaIcon).toBe(AttieIcon)
  expect(getAtCardProvider('https://attie.site/')).toBe(provider)
  expect(getAtCardProvider('https://example.test/')).toBeUndefined()
})
test('unsupported provider returns null after both real query hook calls', () => {
  render(
    provider(
      <AtCard
        view={{...view, uri: 'https://example.test/'}}
        authorDid={authorDid}
      />,
      {author: {isError: false}, attie: {isError: false}},
    ),
  )
  expect(screen.queryByTestId('atCard')).toBeNull()
  expect(mockQuery.mock.calls).toEqual([[authorDid], [undefined]])
})
test('known author, preview styles, thumbnail and native interaction order', () => {
  mockInteraction.focused = true
  const style = {marginTop: 8}
  const v = render(
    provider(
      <AtCard
        view={view}
        authorDid={authorDid}
        preview
        style={style}
        onEmbedInteractionCallback={() => {
          mockOrder.push('open')
        }}
      />,
      {author: {data: author, isError: false}, attie: {isError: false}},
    ),
  )
  expect(mockQuery.mock.calls).toEqual([[authorDid], [undefined]])
  const link = captured('link')
  expect(link).toMatchObject({
    testID: 'atCard',
    shouldProxy: true,
    to: view.uri,
    label: 'Visit Article on Attie',
    style: [
      {w_full: true},
      {rounded_lg: true},
      {border: true},
      {borderColor: 'low'},
      {pointer_events_none: true},
      style,
    ],
  })
  expect(captured('image')).toStrictEqual({
    style: {aspect_card: true},
    source: {uri: view.thumb},
    accessibilityIgnoresInvertColors: true,
    loading: 'lazy',
    useAppleWebpCodec: true,
  })
  expect(captured('avatar')).toStrictEqual({
    avatar: author.avatar,
    size: 32,
    type: 'user',
  })
  expect(screen.getByText('Author')).toBeTruthy()
  expect(screen.getByText('@author.test')).toBeTruthy()
  expect(captured('icon')).toStrictEqual({size: 'md', fill: '#ffffff'})
  expect(
    v
      .UNSAFE_getAllByType(View)
      .some(
        node =>
          Array.isArray(node.props.style) &&
          node.props.style.some(
            (s: unknown) =>
              s &&
              typeof s === 'object' &&
              'backgroundColor' in s &&
              s.backgroundColor === '#552fe0',
          ),
      ),
  ).toBe(true)
  act(link.onPress as () => void)
  act(() => {
    expect((link.onLongPress as () => boolean)()).toBe(false)
  })
  expect(mockOrder).toEqual(['tap', 'open', 'longPress', view.uri])
})
test('missing author and failed author query use branded fallback, while cached author wins', () => {
  const v = render(
    provider(<AtCard view={view} />, {
      author: {isError: false},
      attie: {isError: false},
    }),
  )
  expect(mockQuery.mock.calls).toEqual([[undefined], [mockAttieDid]])
  expect(screen.getByText('Attie')).toBeTruthy()
  expect(screen.getByText('@attie.ai')).toBeTruthy()
  v.rerender(
    provider(<AtCard view={view} authorDid={authorDid} />, {
      author: {isError: true},
      attie: {data: attie, isError: false},
    }),
  )
  expect(mockQuery.mock.calls.slice(-2)).toEqual([[authorDid], [mockAttieDid]])
  expect(screen.getByText('Attie account')).toBeTruthy()
  expect(captured('avatar').avatar).toBe(attie.avatar)
  v.rerender(
    provider(<AtCard view={view} authorDid={authorDid} />, {
      author: {isError: true, data: author},
      attie: {data: attie, isError: false},
    }),
  )
  expect(mockQuery.mock.calls.slice(-2)).toEqual([[authorDid], [undefined]])
  expect(screen.getByText('Author')).toBeTruthy()
})
test('pending author uses DID, absent title and thumbnail, narrow web and translated label', () => {
  mockNative = false
  mockWide = false
  const sparse = {...view, title: '', description: '', thumb: undefined}
  render(
    provider(
      <AtCard view={sparse} authorDid={authorDid} preview={false} />,
      {author: {isError: false}, attie: {isError: false}},
      'de',
    ),
  )
  expect(screen.getAllByText(authorDid)).toHaveLength(2)
  expect(screen.queryByTestId('image')).toBeNull()
  expect(captured('link').onLongPress).toBeUndefined()
  expect(captured('link').style).toStrictEqual([
    {w_full: true},
    {rounded_lg: true},
    {border: true},
    {borderColor: 'low'},
    false,
    undefined,
  ])
  expect(captured('link').label).toBe('Website auf Attie besuchen')
  expect(captured('avatar').avatar).toBeUndefined()
})
