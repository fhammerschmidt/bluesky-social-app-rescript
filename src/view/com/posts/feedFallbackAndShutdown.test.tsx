import {
  createContext as mockCreateContext,
  createElement as mockCreateElement,
  type ReactNode,
  useContext as mockUseContext,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {PROD_DEFAULT_FEED} from '#/lib/constants'
import {DiscoverFallbackHeader} from './DiscoverFallbackHeader'
import {FeedShutdownMsg} from './FeedShutdownMsg'
import {ViewFullThread} from './ViewFullThread'

const mockTheme = (name: string) => ({
  name,
  palette: {contrast_100: 'c100', contrast_200: 'c200'},
  atoms: {
    text: {color: 'text'},
    text_link: {color: 'link'},
    border_contrast_low: {borderColor: 'low'},
  },
})
const mockPalette = {
  text: {color: 'legacy-text'},
  textLight: {color: 'legacy-light'},
  border: {borderColor: 'legacy-border'},
  viewLight: {backgroundColor: 'legacy-bg'},
  link: {color: 'legacy-link'},
}
const mockThemeContext = mockCreateContext(mockTheme('light'))
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockHover = jest.fn((_props: Record<string, unknown>) => {})
const mockSvg = jest.fn((_kind: string, _props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockLegacyLink = jest.fn((_props: Record<string, unknown>) => {})
const mockInlineLink = jest.fn((_props: Record<string, unknown>) => {})
const mockButtons = new Map<string, ButtonProps>()
const mockSpinners = jest.fn((_props: Record<string, unknown>) => {})
type ButtonProps = {
  label: string
  disabled: boolean
  onPress: () => Promise<void>
  variant: string
  color: string
  size: string
  children: ReactNode
}
type Saved = {
  id: string
  type: 'feed'
  value: string
  pinned: boolean
  [key: symbol]: unknown
}
type Mutation = {
  mutateAsync: (arg: unknown) => Promise<unknown>
  isPending: boolean
}
type Query = {data: {savedFeeds?: Saved[] | null} | null | undefined}
type Model = {
  preferences: Query
  remove: Mutation
  replace: Mutation
  select: (feed: string) => void
}
const mockModelContext = mockCreateContext<Model | undefined>(undefined)
const mockTrace: unknown[][] = []
let mockToastFailure: unknown
let mockToastFailureMessage: string | undefined
const mockHoverState = {hovered: true, pressed: false, focused: false}

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockUseContext(mockThemeContext),
  select: (name: string, colors: Record<string, string>) => colors[name],
}))
jest.mock('#/lib/hooks/usePalette', () => ({usePalette: () => mockPalette}))
jest.mock('#/components/Link', () => ({
  Link: (
    props: Record<string, unknown> & {
      children: (interaction: typeof mockHoverState) => ReactNode
    },
  ) => {
    mockLink(props)
    return mockCreateElement(
      MockView,
      {testID: 'thread-link'},
      props.children(mockHoverState),
    )
  },
  InlineLinkText: (props: Record<string, unknown> & {children: ReactNode}) => {
    mockInlineLink(props)
    return mockCreateElement(
      MockText,
      {testID: 'inline-discover'},
      props.children,
    )
  },
}))
jest.mock('#/components/SubtleHover', () => {
  const hover = (props: Record<string, unknown>) => {
    mockHover(props)
    return mockCreateElement(MockView, {testID: 'hover'})
  }
  return {SubtleHover: hover, make: hover}
})
jest.mock('react-native-svg', () => {
  const component =
    (kind: string) =>
    (props: Record<string, unknown> & {children?: ReactNode}) => {
      mockSvg(kind, props)
      return mockCreateElement(MockView, {testID: kind}, props.children)
    }
  return {
    __esModule: true,
    default: component('svg'),
    Line: component('line'),
    Circle: component('circle'),
  }
})
jest.mock('#/components/Typography', () => ({
  Text: ({children, style}: {children: ReactNode; style: object}) =>
    mockCreateElement(MockText, {style}, children),
}))
jest.mock('#/view/com/util/text/Text', () => ({
  Text: ({children, style}: {children: ReactNode; style: object}) =>
    mockCreateElement(MockText, {style}, children),
}))
jest.mock('#/lib/LegacyIcons', () => {
  const Component = (props: Record<string, unknown>) => {
    mockIcon(props)
    return mockCreateElement(MockView, {testID: 'info-circle'})
  }
  return {InfoCircleIcon: Component, InfoCircle$make: Component}
})
jest.mock('#/view/com/util/LegacyLink', () => ({
  TextLink: (props: Record<string, unknown>) => {
    mockLegacyLink(props)
    return mockCreateElement(
      MockText,
      {testID: 'legacy-discover'},
      props.text as string,
    )
  },
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => mockUseContext(mockModelContext)?.preferences,
  useRemoveFeedMutation: () => mockUseContext(mockModelContext)?.remove,
  useReplaceForYouWithDiscoverFeedMutation: () =>
    mockUseContext(mockModelContext)?.replace,
}))
jest.mock('#/state/shell/selectedFeed', () => ({
  useSetSelectedFeed: () => mockUseContext(mockModelContext)?.select,
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, options?: unknown) => {
    mockTrace.push(['toast', message, options])
    if (message === mockToastFailureMessage) {
      // oxlint-disable-next-line typescript/only-throw-error -- check arbitrary native rejection identity
      throw mockToastFailure
    }
  },
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, details: unknown) => {
      mockTrace.push(['error', message, details])
    },
  },
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButtons.set(props.label, props)
    return mockCreateElement(MockView, {testID: props.label}, props.children)
  },
  ButtonText: ({children}: {children: ReactNode}) =>
    mockCreateElement(MockText, {}, children),
  ButtonIcon: (props: Record<string, unknown>) => {
    mockSpinners(props)
    return mockCreateElement(MockView, {testID: 'spinner'})
  },
}))

const i18n = setupI18n({
  locale: 'de',
  messages: {
    de: {
      F3IYDh: 'Thread DE',
      Cq0UNG: 'Keine Beiträge DE, <0/>.',
      DCBANM: 'Nicht online DE <0>Entdecken DE</0>.',
      'bgd/oh': 'Discover Link DE',
      W44VX5: 'Entfernen DE',
      '1rnHcc': 'Ersetzen DE',
      lLrUFY: 'Entfernt DE',
      '/X+NF+': 'Ersetzt DE',
      BUQ9V9: 'Fehler DE',
    },
  },
})
const wrap = (children: ReactNode, name = 'light', model?: Model) =>
  mockCreateElement(
    I18nProvider,
    {i18n},
    mockCreateElement(
      mockThemeContext.Provider,
      {value: mockTheme(name)},
      mockCreateElement(mockModelContext.Provider, {value: model}, children),
    ),
  )
const normalize = (props: Record<string, unknown>) =>
  Object.fromEntries(
    Object.entries(props).filter(([k]) => k !== 'children' && k !== 'onPress'),
  )
const discoverUri = PROD_DEFAULT_FEED('whats-hot')
const symbol = Symbol('extra')
const ourFeed: Saved = {
  id: 'ours',
  type: 'feed',
  value: 'feed-a',
  pinned: true,
  [symbol]: 42,
}
const discover: Saved = {
  id: 'discover',
  type: 'feed',
  value: discoverUri,
  pinned: true,
  [symbol]: 43,
}
const deferred = () => {
  let resolve!: (value: unknown) => void, reject!: (reason: unknown) => void
  const promise = new Promise<unknown>((a, b) => {
    resolve = a
    reject = b
  })
  return {promise, resolve, reject}
}
const observedFeed = (feed: Saved, label: string) =>
  new Proxy(feed, {
    get(target, key, receiver) {
      mockTrace.push(['get', label, String(key)])
      return Reflect.get(target, key, receiver)
    },
  })
const makeModel = (
  feeds: Saved[] | null | undefined,
  removePending = false,
  replacePending = false,
) => {
  const remove = deferred(),
    replace = deferred()
  const removeFeed = jest.fn((arg: unknown) => {
    mockTrace.push(['remove', arg])
    return remove.promise
  })
  const replaceFeed = jest.fn((arg: unknown) => {
    mockTrace.push(['replace', arg])
    return replace.promise
  })
  const select = jest.fn((value: string) => {
    mockTrace.push(['select', value])
  })
  const preferenceData = {
    get savedFeeds() {
      mockTrace.push(['saved-feeds'])
      return feeds
    },
  }
  const query = {
    get data() {
      mockTrace.push(['query-data'])
      return preferenceData
    },
  }
  const model: Model = {
    preferences: query,
    remove: {
      get mutateAsync() {
        mockTrace.push(['remove-mutate'])
        return removeFeed
      },
      get isPending() {
        mockTrace.push(['remove-pending'])
        return removePending
      },
    },
    replace: {
      get mutateAsync() {
        mockTrace.push(['replace-mutate'])
        return replaceFeed
      },
      get isPending() {
        mockTrace.push(['replace-pending'])
        return replacePending
      },
    },
    select,
  }
  return {model, remove, replace, removeFeed, replaceFeed, select}
}
const clear = () => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockButtons.clear()
  mockToastFailure = undefined
  mockToastFailureMessage = undefined
}
beforeEach(clear)

test.each(['light', 'dim', 'dark'])(
  'thread links and SVG geometry in the %s theme',
  themeName => {
    const take = (Component: typeof ViewFullThread) => {
      clear()
      const uri = 'at://did:plc:someone/app.bsky.feed.post/abc'
      const m = render(wrap(mockCreateElement(Component, {uri}), themeName))
      expect(m.getByText('Thread DE')).toBeTruthy()
      expect(mockLink.mock.calls[0][0].to).toBe(
        '/profile/did:plc:someone/post/abc',
      )
      const svg = mockSvg.mock.calls.map(
        ([kind, props]) => [kind, normalize(props)] as const,
      )
      expect(svg.map(([kind]) => kind)).toEqual([
        'svg',
        'line',
        'circle',
        'circle',
        'circle',
      ])
      expect(svg[0][1]).toMatchObject({width: '4', height: '40'})
      expect(svg[1][1]).toMatchObject({
        stroke: themeName === 'light' ? 'c100' : 'c200',
        strokeWidth: '2',
      })
      expect(svg.slice(2, 5).map(([, props]) => props)).toEqual(
        ['22', '28', '34'].map(cy => ({cx: '2', cy, r: '1.5', fill: 'c200'})),
      )
      expect(mockHover.mock.calls[0][0]).toMatchObject({
        hover: true,
        style: {top: 8, bottom: -5},
      })
      m.rerender(
        wrap(
          mockCreateElement(Component, {
            uri: 'at://did:plc:other/app.bsky.feed.post/new',
          }),
          themeName,
        ),
      )
      expect(mockLink.mock.calls.at(-1)?.[0].to).toBe(
        '/profile/did:plc:other/post/new',
      )
      m.unmount()
    }
    take(ViewFullThread)
  },
)

test('fallback keeps the translated self-closing component placeholder and raw style', () => {
  const take = (Component: typeof DiscoverFallbackHeader) => {
    clear()
    const m = render(wrap(mockCreateElement(Component)))
    expect(m.getByText('Discover')).toBeTruthy()
    expect(m.getByText(/Keine Beiträge DE/)).toBeTruthy()
    expect(mockLegacyLink.mock.calls[0][0]).toMatchObject({
      type: 'md-medium',
      href: '/profile/bsky.app/feed/whats-hot',
      text: 'Discover',
      style: mockPalette.link,
    })
    expect(mockIcon.mock.calls[0][0]).toMatchObject({
      size: 36,
      strokeWidth: 1.5,
      style: mockPalette.textLight,
    })
    m.unmount()
  }
  take(DiscoverFallbackHeader)
})

test.each(
  [
    undefined,
    null,
    [],
    [{...ourFeed, pinned: false}],
    [ourFeed],
    [ourFeed, {...discover, pinned: false}],
    [ourFeed, discover],
  ].map(feeds => ({feeds})),
)(
  'shutdown controls depend on exact saved-feed references and independent pending flags',
  ({feeds}) => {
    const take = (
      Component: typeof FeedShutdownMsg,
      removePending: boolean,
      replacePending: boolean,
    ) => {
      clear()
      const source = feeds?.map((f, i) => observedFeed(f, `feed${i}`)) ?? feeds
      const {model} = makeModel(source, removePending, replacePending)
      const m = render(
        wrap(mockCreateElement(Component, {feedUri: 'feed-a'}), 'light', model),
      )
      expect(m.getByText('Entdecken DE')).toBeTruthy()
      const hasFeed = Boolean(
        feeds?.some(feed => feed.value === 'feed-a' && feed.pinned),
      )
      const hasDiscover = Boolean(
        feeds?.find(feed => feed.value === discoverUri)?.pinned,
      )
      expect([...mockButtons.keys()]).toEqual(
        hasFeed
          ? hasDiscover
            ? ['Entfernen DE']
            : ['Entfernen DE', 'Ersetzen DE']
          : [],
      )
      for (const button of mockButtons.values())
        expect(button.disabled).toBe(removePending || replacePending)
      expect(mockSpinners.mock.calls.length).toBe(
        hasFeed
          ? Number(removePending) + Number(!hasDiscover && replacePending)
          : 0,
      )
      expect(mockTrace.slice(0, 5)).toEqual([
        ['query-data'],
        ['remove-mutate'],
        ['remove-pending'],
        ['replace-mutate'],
        ['replace-pending'],
      ])
      expect(mockInlineLink.mock.calls[0][0]).toMatchObject({
        to: '/profile/bsky.app/feed/whats-hot',
        label: 'Discover Link DE',
      })
      m.unmount()
    }
    for (const a of [false, true])
      for (const b of [false, true]) take(FeedShutdownMsg, a, b)
  },
)

test.each([
  'remove-success',
  'replace-success',
  'remove-reject',
  'replace-reject',
  'remove-toast-throws',
  'replace-toast-throws',
  'remove-warning-throws',
  'replace-warning-throws',
] as const)(
  'shutdown %s keeps raw failures, mutation payload identities and exact Promise turns',
  async scenario => {
    const take = async (Component: typeof FeedShutdownMsg) => {
      clear()
      const removing = scenario.startsWith('remove')
      const {model, remove, replace, removeFeed, replaceFeed} = makeModel([
        ourFeed,
        removing ? discover : {...discover, pinned: false},
      ])
      const discoverConfig = model.preferences.data?.savedFeeds?.[1]
      const m = render(
        wrap(mockCreateElement(Component, {feedUri: 'feed-a'}), 'light', model),
      )
      mockTrace.length = 0
      const button = mockButtons.get(removing ? 'Entfernen DE' : 'Ersetzen DE')
      if (!button) throw Error('missing action')
      const pending = removing ? remove : replace
      const raw = {
        raw: Symbol('raw'),
        get RE_EXN_ID() {
          throw Error('must not inspect native exception')
        },
      }
      const rawWarning = {warning: true}
      if (scenario.endsWith('toast-throws')) {
        mockToastFailureMessage = removing ? 'Entfernt DE' : 'Ersetzt DE'
        mockToastFailure = raw
      }
      if (scenario.endsWith('warning-throws')) {
        mockToastFailureMessage = 'Fehler DE'
        mockToastFailure = rawWarning
      }
      let result: unknown, reason: unknown
      const done = button.onPress().then(
        v => {
          result = v
          mockTrace.push(['done', v])
        },
        e => {
          reason = e
          mockTrace.push(['rejected', e])
        },
      )
      if (removing) expect(removeFeed.mock.calls[0][0]).toBe(ourFeed)
      else {
        const payload = replaceFeed.mock.calls[0][0] as Record<string, unknown>
        expect(payload.forYouFeedConfig).toBe(ourFeed)
        expect(payload.discoverFeedConfig).toBe(discoverConfig)
        expect(Reflect.ownKeys(payload)).toEqual([
          'forYouFeedConfig',
          'discoverFeedConfig',
        ])
      }
      expect(mockTrace).toHaveLength(1)
      const shouldReject =
        scenario.endsWith('reject') || scenario.endsWith('warning-throws')
      if (shouldReject) pending.reject(raw)
      else pending.resolve('ignored')
      const ticks: number[] = []
      for (let i = 0; i < 5; i++) {
        await Promise.resolve()
        ticks.push(mockTrace.length)
      }
      await done
      if (scenario.endsWith('warning-throws')) expect(reason).toBe(rawWarning)
      else expect(result).toBeUndefined()
      const expectedEvents = scenario.endsWith('warning-throws')
        ? [removing ? 'remove' : 'replace', 'toast', 'rejected']
        : scenario.endsWith('reject')
          ? [removing ? 'remove' : 'replace', 'toast', 'error', 'done']
          : scenario.endsWith('toast-throws')
            ? removing
              ? ['remove', 'toast', 'toast', 'error', 'done']
              : ['replace', 'select', 'toast', 'toast', 'error', 'done']
            : removing
              ? ['remove', 'toast', 'select', 'done']
              : ['replace', 'select', 'toast', 'done']
      expect(mockTrace.map(event => event[0])).toEqual(expectedEvents)
      if (scenario.endsWith('reject') || scenario.endsWith('toast-throws'))
        expect(mockTrace.find(event => event[0] === 'error')?.[2]).toEqual({
          message: raw,
        })
      expect(ticks[4]).toBe(expectedEvents.length)
      m.unmount()
    }
    await take(FeedShutdownMsg)
  },
)

test('shutdown callbacks retain stable mutation dependencies across pending-only updates', () => {
  const take = (Component: typeof FeedShutdownMsg) => {
    clear()
    const data = makeModel([
      observedFeed(ourFeed, 'ours'),
      observedFeed({...discover, pinned: false}, 'discover'),
    ])
    const m = render(
      wrap(
        mockCreateElement(Component, {feedUri: 'feed-a'}),
        'light',
        data.model,
      ),
    )
    const remove = mockButtons.get('Entfernen DE')?.onPress,
      replace = mockButtons.get('Ersetzen DE')?.onPress
    mockButtons.clear()
    mockTrace.length = 0
    const pendingModel = {
      ...data.model,
      remove: {...data.model.remove, isPending: true},
    }
    m.rerender(
      wrap(
        mockCreateElement(Component, {feedUri: 'feed-a'}),
        'dark',
        pendingModel,
      ),
    )
    expect(
      mockTrace.filter(event => event[0] === 'get' && event[2] === 'value'),
    ).toEqual([])
    const result = [
      mockButtons.get('Entfernen DE')?.onPress === remove,
      mockButtons.get('Ersetzen DE')?.onPress === replace,
      mockButtons.get('Entfernen DE')?.disabled,
      mockButtons.get('Ersetzen DE')?.disabled,
    ]
    m.unmount()
    return result
  }
  expect(take(FeedShutdownMsg)).toEqual([true, true, true, true])
})

test('shutdown reevaluates when the saved-feed array changes within a stable preferences envelope', () => {
  const take = (Component: typeof FeedShutdownMsg) => {
    clear()
    const data = makeModel([ourFeed, discover])
    const preferences = {savedFeeds: [ourFeed, discover]}
    const model = {...data.model, preferences: {data: preferences}}
    const m = render(
      wrap(mockCreateElement(Component, {feedUri: 'feed-a'}), 'light', model),
    )
    expect([...mockButtons.keys()]).toEqual(['Entfernen DE'])
    mockButtons.clear()
    preferences.savedFeeds = [ourFeed]
    m.rerender(
      wrap(mockCreateElement(Component, {feedUri: 'feed-a'}), 'dark', model),
    )
    expect([...mockButtons.keys()]).toEqual(['Entfernen DE', 'Ersetzen DE'])
    m.unmount()
  }
  take(FeedShutdownMsg)
})
