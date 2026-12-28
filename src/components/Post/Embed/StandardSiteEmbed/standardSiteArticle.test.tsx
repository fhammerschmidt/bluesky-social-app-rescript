import {type ComponentType, type ReactNode} from 'react'
import {View} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {StandardSiteEmbed} from './StandardSiteEmbed'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockMetric = jest.fn<void, [string, Record<string, unknown>]>()
const mockOrder: string[] = []
let mockNative = true
let mockWeb = false
const atom = (key: string) => ({[key]: true})
const view: app.bsky.embed.external.ViewExternal = {
  uri: 'https://example.test/article',
  title: 'Article',
  description: 'Description',
}
const source: app.bsky.embed.external.ViewExternalSource = {
  uri: 'https://example.test/publication',
  title: 'Publication',
  theme: {
    accentRGB: {r: 0, g: 0, b: 0},
    accentForegroundRGB: {r: 255, g: 255, b: 255},
  },
}
const makeView = (
  overrides: Record<string, unknown>,
): app.bsky.embed.external.ViewExternal => ({...view, ...overrides})
const documentRef = {uri: 'at://did:plc:abc/site.standard.document/bar'}
const publicationRef = {uri: 'at://did:plc:abc/site.standard.publication/foo'}
jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {},
    {
      get: (_target, key) =>
        key === 'rounded_lg' ? {borderRadius: 12} : {[String(key)]: true},
    },
  ),
  useTheme: () => ({
    atoms: {
      text: {color: 'text'},
      text_inverted: {color: 'inverted'},
      bg: {backgroundColor: 'normal'},
      bg_contrast_25: {backgroundColor: 'active'},
      border_contrast_low: {borderColor: 'low'},
      border_contrast_high: {borderColor: 'high'},
      text_contrast_medium: {color: 'medium'},
    },
  }),
  web: (props: unknown) => (mockWeb ? props : undefined),
  utils: jest.requireActual('#/alf/util/colorGeneration'),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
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
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (kind: string, value: Record<string, unknown>) => {
      mockOrder.push(kind)
      mockMetric(kind, value)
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
jest.mock('#/components/icons/SvgIconClock', () => ({
  Clock_Stroke2_Corner0_Rounded: mockComponent('clock'),
}))
jest.mock('./StandardSiteMetaRow', () => {
  const StandardSiteMetaRow = mockComponent('meta')
  return {StandardSiteMetaRow, make: StandardSiteMetaRow}
})
jest.mock('./StandardSitePublicationCard', () => {
  const PublicationCard = mockComponent('publication'),
    PublicationFooter = mockComponent('footer')
  return {
    PublicationCard,
    PublicationFooter,
    Card$make: PublicationCard,
    Footer$make: PublicationFooter,
  }
})
jest.mock('./StandardSiteSubscribeButton', () => {
  const SubscribeButton = mockComponent('subscribe')
  return {SubscribeButton, make: SubscribeButton}
})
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
      children: (i: {pressed: boolean}) => ReactNode
    },
  ) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View: Host} =
      jest.requireActual<typeof import('react-native')>('react-native')
    mockCapture('link', {...props, children: undefined})
    return createElement(
      Host,
      {testID: 'article'},
      props.children({pressed: false}),
    )
  },
}))
function provider(children: ReactNode, locale = 'en') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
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
  mockWeb = false
})
test('ordinary article uses single peek link, raw meta view, native share, haptics and telemetry', () => {
  const style = {marginTop: 8}
  const v = render(
    provider(
      <StandardSiteEmbed
        view={view}
        style={style}
        onEmbedInteractionCallback={() => {
          mockOrder.push('open')
        }}
      />,
    ),
  )
  const link = captured('link')
  expect(link).toMatchObject({
    peek: true,
    shouldProxy: true,
    to: view.uri,
    label: 'Article',
    style: [{borderRadius: 12}],
  })
  expect(Object.hasOwn(link, 'onMouseEnter')).toBe(false)
  expect(captured('meta').view).toBe(view)
  expect(screen.queryByTestId('footer')).toBeNull()
  expect(screen.queryByTestId('publication')).toBeNull()
  expect(
    v
      .UNSAFE_getAllByType(View)
      .some(
        node =>
          Array.isArray(node.props.style) &&
          node.props.style.some(
            (s: unknown) =>
              !!s &&
              typeof s === 'object' &&
              'borderBottomLeftRadius' in s &&
              s.borderBottomLeftRadius === 12,
          ),
      ),
  ).toBe(true)
  act(link.onPress as () => void)
  act(link.onLongPress as () => void)
  expect(mockOrder).toEqual([
    'tap',
    'open',
    'embed:standardSite:article:press',
    'longPress',
    view.uri,
    'embed:standardSite:article:longPress',
  ])
  expect(mockMetric.mock.calls).toEqual([
    ['embed:standardSite:article:press', {url: view.uri}],
    ['embed:standardSite:article:longPress', {url: view.uri}],
  ])
})
test('document with footer preserves actual ref predicates, localized date, reading time and separate links', () => {
  mockWeb = true
  const createdAt = '2026-03-20T12:00:00.000Z'
  const document = makeView({
    source,
    associatedRefs: [publicationRef, documentRef],
    thumb: 'https://example.test/thumb.png',
    createdAt,
    readingTime: 5,
  })
  const v = render(
    provider(<StandardSiteEmbed view={document} preview />, 'de'),
  )
  expect(captured('image')).toStrictEqual({
    source: {uri: document.thumb},
    style: [atom('aspect_card')],
    accessibilityIgnoresInvertColors: true,
    loading: 'lazy',
    useAppleWebpCodec: true,
  })
  expect(captured('footer').view).toBe(document)
  expect(captured('footer').themeColors).toStrictEqual({
    custom: true,
    accent: '#000000',
    accentForeground: '#ffffff',
  })
  expect(screen.queryByTestId('meta')).toBeNull()
  const i18n = setupI18n({locale: 'de', messages: {de}})
  expect(
    screen.getByText(i18n.date(new Date(createdAt), {dateStyle: 'long'})),
  ).toBeTruthy()
  expect(screen.getByText('5 Min.')).toBeTruthy()
  expect(captured('clock').size).toBe('xs')
  expect(captured('footer').interactedOuter).toBe(false)
  act(captured('link').onMouseEnter as () => void)
  expect(captured('footer').interactedOuter).toBe(true)
  act(captured('link').onMouseLeave as () => void)
  expect(captured('footer').interactedOuter).toBe(false)
  expect(
    v
      .UNSAFE_getAllByType(View)
      .some(
        node =>
          Array.isArray(node.props.style) &&
          node.props.style.some(
            (s: unknown) =>
              !!s && typeof s === 'object' && 'borderBottomLeftRadius' in s,
          ),
      ),
  ).toBe(false)
  act(captured('footer').onPress as () => void)
  act(captured('footer').onLongPress as () => void)
  expect(mockOrder).toEqual([
    'tap',
    'embed:standardSite:publication:press',
    'longPress',
    source.uri,
    'embed:standardSite:publication:longPress',
  ])
})
test('publication-only view passes original raw source and theme to publication card', () => {
  const publication = makeView({source, associatedRefs: [publicationRef]})
  const style = {marginTop: 10}
  render(
    provider(<StandardSiteEmbed view={publication} style={style} preview />),
  )
  expect(screen.queryByTestId('article')).toBeNull()
  expect(captured('publication')).toMatchObject({
    view: publication,
    style,
    preview: true,
    themeColors: {custom: true, accent: '#000000', accentForeground: '#ffffff'},
  })
  expect(captured('publication').view).toBe(publication)
})
test('web plain external card fallback label and no native long press', () => {
  mockNative = false
  mockWeb = true
  render(
    provider(
      <StandardSiteEmbed view={{...view, title: '', description: ''}} />,
      'de',
    ),
  )
  const link = captured('link')
  expect(link.label).toBe('Link zu example.test öffnen')
  expect(link.onLongPress).toBeUndefined()
  expect(Object.hasOwn(link, 'onMouseEnter')).toBe(true)
  expect(screen.queryByTestId('image')).toBeNull()
})
test('zero reading time is the original falsy numeric child, no clock', () => {
  const article = makeView({associatedRefs: [documentRef], readingTime: 0})
  const r = render(provider(<StandardSiteEmbed view={article} />))
  expect(screen.queryByTestId('clock')).toBeNull()
  expect(
    r
      .UNSAFE_getAllByType(View)
      .some(
        node =>
          Array.isArray(node.props.children) && node.props.children.includes(0),
      ),
  ).toBe(true)
})
