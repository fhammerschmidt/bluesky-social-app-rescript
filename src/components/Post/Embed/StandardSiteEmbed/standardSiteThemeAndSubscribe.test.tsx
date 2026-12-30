import {type ComponentType, type ReactNode} from 'react'
import {View} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {SubscribeButton} from './StandardSiteSubscribeButton'
import {StandardSiteThemeProvider} from './StandardSiteThemeProvider'

type Fields = Record<string | symbol, unknown>
type Theme = {atoms: Fields; palette: Fields; opaque: object}
type Themes = {
  light: Theme
  dark: Theme
  dim: Theme
  lightPalette: Fields
  darkPalette: Fields
  dimPalette: Fields
}
type Alf = {
  themeName: 'light' | 'dark' | 'dim'
  theme: Theme
  themes: Themes
  fonts: object
  flags: object
  [key: symbol]: unknown
}
type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockMetric = jest.fn<void, [string, Fields]>()
const mockOrder: string[] = []
let mockNative = true
const token = Symbol('extra')
const makeTheme = (name: string): Theme => ({
  atoms: {text: {color: name}, text_inverted: {color: 'old'}, [token]: 'atoms'},
  palette: {primary_500: name, contrast_900: 'old', [token]: 'palette'},
  opaque: {name},
})
const themes: Themes = {
  light: makeTheme('light'),
  dark: makeTheme('dark'),
  dim: makeTheme('dim'),
  lightPalette: {old: 'light'},
  darkPalette: {old: 'dark'},
  dimPalette: {old: 'dim'},
}
const alf: Alf = {
  themeName: 'dark',
  theme: themes.dark,
  themes,
  fonts: {scale: 1.75},
  flags: {experimental: true},
  [token]: {opaque: true},
}
const view: app.bsky.embed.external.ViewExternal = {
  uri: 'https://leaflet.pub/post',
  title: 'Article',
  description: 'Description',
  source: {
    uri: 'https://leaflet.pub/publication',
    title: 'Publication',
    theme: {
      accentRGB: {r: 0, g: 0, b: 0},
      accentForegroundRGB: {r: 255, g: 255, b: 255},
    },
  },
}
jest.mock('#/alf', () => {
  const {createContext, useContext} =
    jest.requireActual<typeof import('react')>('react')
  const Context = createContext<Alf>(undefined as unknown as Alf)
  return {
    Context,
    useAlf: () => useContext(Context),
    themeForName: (themes: Themes, name: Alf['themeName']) => themes[name],
    atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
    utils: jest.requireActual('#/alf/util/colorGeneration'),
  }
})
const {Context} = jest.requireMock<{Context: React.Context<Alf>}>('#/alf')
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
  shareUrl: (url: string) => {
    mockOrder.push(url)
    return Promise.resolve()
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (kind: string, value: Fields) => {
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
jest.mock('#/components/icons/community/SvgIconCommunityLeaflet', () => ({
  Leaflet: mockComponent('leaflet'),
}))
jest.mock('#/components/icons/community/SvgIconCommunityPckt', () => ({
  Pckt: mockComponent('pckt'),
}))
jest.mock('#/components/icons/community/SvgIconCommunityOffprint', () => ({
  Offprint: mockComponent('offprint'),
}))
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowTopRight_Stroke2_Corner0_Rounded: mockComponent('arrow'),
}))
jest.mock('#/components/Button', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonIcon: mockComponent('button-icon'),
    ButtonText: (props: Captured) => createElement(Text, {}, props.children),
  }
})
jest.mock('#/components/Link', () => {
  const {createElement, useContext} =
    jest.requireActual<typeof import('react')>('react')
  const {View: Host} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Link: (props: Captured) => {
      const {Context} = jest.requireMock<{Context: React.Context<Alf>}>('#/alf')
      mockCapture('link', props)
      mockCapture('theme', {value: useContext(Context)})
      return createElement(Host, {testID: 'link'}, props.children)
    },
  }
})
function ThemeProbe() {
  const {useContext} = jest.requireActual<typeof import('react')>('react')
  mockCapture('theme', {value: useContext(Context)})
  return <View testID="probe" />
}
function provider(children: ReactNode, value = alf, locale = 'en') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return (
    <I18nProvider i18n={i18n}>
      <Context.Provider value={value}>{children}</Context.Provider>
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
})
test('overriding theme preserves unknown properties, selected theme, parent fonts and flags', () => {
  const v = render(
    provider(
      <StandardSiteThemeProvider view={view}>
        <ThemeProbe />
      </StandardSiteThemeProvider>,
    ),
  )
  const result = captured('theme').value as Alf
  expect(result).not.toBe(alf)
  expect(result.fonts).toBe(alf.fonts)
  expect(result.flags).toBe(alf.flags)
  expect(result[token]).toBe(alf[token])
  expect(result.theme).toBe(result.themes.dark)
  for (const name of ['light', 'dark', 'dim'] as const) {
    const t = result.themes[name]
    expect(t.opaque).toBe(themes[name].opaque)
    expect(t.atoms[token]).toBe('atoms')
    expect(t.palette[token]).toBe('palette')
    expect(t.atoms.text_inverted).toEqual({color: '#ffffff'})
    expect(t.palette).toMatchObject({
      contrast_900: '#000000',
      contrast_300: '#ffffff',
    })
  }
  expect(alf.themes.dark.palette.contrast_900).toBe('old')
  const replacement: Alf = {
    ...alf,
    themeName: 'light',
    theme: themes.light,
    fonts: {scale: 2},
  }
  v.rerender(
    provider(
      <StandardSiteThemeProvider view={view}>
        <ThemeProbe />
      </StandardSiteThemeProvider>,
      replacement,
    ),
  )
  expect((captured('theme').value as Alf).fonts).toBe(replacement.fonts)
  expect((captured('theme').value as Alf).theme).toBe(
    (captured('theme').value as Alf).themes.light,
  )
})
test('missing theme returns children with exact parent context', () => {
  const partial: app.bsky.embed.external.ViewExternal = {
    ...view,
    source: {uri: 'https://leaflet.pub/publication', title: 'Publication'},
  }
  render(
    provider(
      <StandardSiteThemeProvider view={partial}>
        <ThemeProbe />
      </StandardSiteThemeProvider>,
    ),
  )
  expect(captured('theme').value).toBe(alf)
})
test('highlighted publisher and custom theme, native focus identity and ordered telemetry', () => {
  const onFocus = jest.fn()
  const style = {marginTop: 8}
  render(
    provider(
      <SubscribeButton
        view={view}
        preview
        style={style}
        linkProps={{tabIndex: 0, onFocus}}
        onEmbedInteractionCallback={() => {
          mockOrder.push('open')
        }}
      />,
    ),
  )
  const link = captured('link')
  expect(link).toMatchObject({
    to: view.source?.uri,
    shouldProxy: true,
    label: 'Subscribe to Publication on Leaflet',
    size: 'small',
    color: 'secondary_inverted',
    tabIndex: 0,
    style: [style, {gap_sm: true}, {pointer_events_none: true}],
  })
  expect(link.onFocus).toBe(onFocus)
  expect(screen.getByText('Subscribe on Leaflet')).toBeTruthy()
  expect((captured('theme').value as Alf).theme.palette.contrast_900).toBe(
    '#000000',
  )
  act(link.onPress as () => void)
  act(link.onLongPress as () => void)
  expect(mockOrder).toEqual([
    'tap',
    'open',
    'embed:standardSite:subscribe:press',
    'longPress',
    view.source?.uri,
    'embed:standardSite:subscribe:longPress',
  ])
  expect(mockMetric.mock.calls).toEqual([
    ['embed:standardSite:subscribe:press', {url: view.source?.uri}],
    ['embed:standardSite:subscribe:longPress', {url: view.source?.uri}],
  ])
})
test('low contrast unknown publisher uses default theme, web omits native long press', () => {
  mockNative = false
  const unsupported: app.bsky.embed.external.ViewExternal = {
    ...view,
    source: {
      uri: 'https://example.test/publication',
      title: '',
      theme: {
        accentRGB: {r: 200, g: 200, b: 200},
        accentForegroundRGB: {r: 205, g: 205, b: 205},
      },
    },
  }
  render(provider(<SubscribeButton view={unsupported} />, alf, 'de'))
  expect(captured('theme').value).toBe(alf)
  const link = captured('link')
  expect(link.onLongPress).toBeUndefined()
  expect(link.label).toBe('Seite besuchen')
  expect(link.style).toStrictEqual([
    undefined,
    {gap_sm: true},
    {pointer_events_auto: true},
  ])
  act(link.onPress as () => void)
  expect(mockOrder).toEqual(['tap', 'embed:standardSite:publicationCta:press'])
})
test('missing source mounts no button', () => {
  render(provider(<SubscribeButton view={{...view, source: undefined}} />))
  expect(screen.queryByTestId('link')).toBeNull()
  expect(mockMetric).not.toHaveBeenCalled()
})
test.each([118, 119])(
  'real contrast boundary %i for white foreground preserves custom/default selection',
  grey => {
    const candidate: app.bsky.embed.external.ViewExternal = {
      ...view,
      source: {
        uri: 'https://leaflet.pub/publication',
        title: 'Publication',
        theme: {
          accentRGB: {r: grey, g: grey, b: grey},
          accentForegroundRGB: {r: 255, g: 255, b: 255},
        },
      },
    }
    render(provider(<SubscribeButton view={candidate} />))
    if (grey === 118) expect(captured('theme').value).not.toBe(alf)
    else expect(captured('theme').value).toBe(alf)
  },
)
test.each([
  null,
  {},
  {accentRGB: null, accentForegroundRGB: {r: 255, g: 255, b: 255}},
])(
  'nullish or partial raw source theme %p leaves parent context exact',
  theme => {
    const candidate = {
      ...view,
      source: {...view.source, theme},
    } as unknown as app.bsky.embed.external.ViewExternal
    render(
      provider(
        <StandardSiteThemeProvider view={candidate}>
          <ThemeProbe />
        </StandardSiteThemeProvider>,
      ),
    )
    expect(captured('theme').value).toBe(alf)
  },
)
