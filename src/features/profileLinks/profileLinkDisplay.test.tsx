jest.unmock('multiformats/cid')

import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {parseCid} from '@atproto/lex'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync, renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type useAnalytics} from '#/analytics'
import {DragHandle} from './components/DragHandle'
import {LinkDestination} from './components/LinkDestination'
import * as favicon from './components/LinkFavicon'
import {LinkHoverPreview} from './components/LinkHoverPreview'
import * as logos from './components/ProviderLogo'
import {SupportedSitesDialog} from './components/SupportedSitesDialog'
import {logProfileLinkChanges} from './metrics'
import {useSupportPalette} from './palette'
import {type SupportProvider, supportProviders} from './profileLinkProviders'
import {type ProfileLink} from './profileLinkTypes'

const mockPalette = {
  positive_600: 'p600',
  positive_400: 'p400',
  positive_700: 'p700',
  positive_300: 'p300',
  positive_25: 'p25',
  positive_100: 'p100',
  white: '#fff',
  black: '#000',
}
const mockAtoms = {
  text_contrast_low: {color: '#999'},
  text_contrast_medium: {color: '#555'},
  text_contrast_high: {color: '#111'},
  text: {color: '#000'},
  border_contrast_low: {borderColor: '#aaa'},
}
let mockTheme = {palette: mockPalette, atoms: mockAtoms, name: 'light'}
let mockWeb = false
const mockImage = jest.fn((_props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockTooltip = jest.fn(
  (_kind: string, _props: Record<string, unknown>) => {},
)
const mockOuter = jest.fn((_opts: unknown) => {})
const mockClose = jest.fn()

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  web: (style: unknown) => (mockWeb ? style : undefined),
  flattenToCSS: (styles: object[]) => Object.assign({}, ...styles),
  utils: {alpha: (color: string, amount: number) => `${color}:${amount}`},
}))
jest.mock('@bsky.app/alf', () => ({
  utils: {alpha: (color: string, amount: number) => `${color}:${amount}`},
}))
jest.mock('#/components/Tooltip/TooltipStyle', () => ({
  arrowSize: 12,
  minEdgeSpace: 16,
  getTooltipStyle: (_theme: unknown, _variant: string) => ({
    surface: '#fff',
    border: {color: undefined, width: 0},
  }),
}))
jest.mock('@radix-ui/react-tooltip', () => {
  function component(kind: string) {
    return function C({
      children,
      ...props
    }: PropsWithChildren<Record<string, unknown>>) {
      'use no memo'
      mockTooltip(kind, props)
      return <MockView testID={`tooltip-${kind}`}>{children}</MockView>
    }
  }
  return {
    Provider: component('provider'),
    Root: component('root'),
    Trigger: component('trigger'),
    Portal: component('portal'),
    Content: component('content'),
    Arrow: component('arrow'),
  }
})
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren) => (
    <MockText {...props}>{children}</MockText>
  ),
}))
jest.mock('#/components/Button', () => ({
  ButtonIcon: () => <MockText>fallback-icon</MockText>,
}))
jest.mock('expo-image', () => ({
  Image: (props: Record<string, unknown>) => {
    'use no memo'
    mockImage(props)
    return <MockView testID="favicon-image" />
  },
}))
jest.mock('#/components/icons/TEMPLATE', () => {
  function factory() {
    return function Icon(props: Record<string, unknown>) {
      'use no memo'
      mockIcon(props)
      return <MockView testID="icon" />
    }
  }
  return {
    createSinglePathSVG: factory,
    createMultiPathSVG: factory,
    createSVG: factory,
  }
})
jest.mock('#/components/Dialog', () => ({
  Outer: ({
    children,
    nativeOptions,
  }: PropsWithChildren<{nativeOptions: unknown}>) => {
    mockOuter(nativeOptions)
    return <MockView>{children}</MockView>
  },
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({
    label,
    children,
    style,
  }: PropsWithChildren<{label: string; style: object}>) => (
    <MockView accessibilityLabel={label} accessibilityHint="" style={style}>
      {children}
    </MockView>
  ),
}))

function reset(locale: 'en' | 'de' = 'en') {
  jest.clearAllMocks()
  mockTheme = {palette: mockPalette, atoms: mockAtoms, name: 'light'}
  mockWeb = locale === 'de'
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
}
function json(tree: {toJSON: () => unknown}) {
  return JSON.parse(JSON.stringify(tree.toJSON()))
}
function paletteCases(usePalette: typeof useSupportPalette) {
  reset()
  const hook = renderHook(() => usePalette())
  const output = []
  expect(hook.result.current).toEqual({
    bg: 'p600',
    bgHover: 'p700',
    fg: '#fff',
    tintBg: 'p25',
    tintBorder: 'p100',
    tintText: 'p700',
  })
  output.push(hook.result.current)
  for (const name of ['dark', 'dim']) {
    mockTheme = {...mockTheme, name}
    hook.rerender(undefined)
    expect(hook.result.current.bg).toBe('p400')
    expect(hook.result.current.bgHover).toBe('p300')
    output.push(hook.result.current)
  }
  hook.unmount()
  return output
}
function metricsCases(log: typeof logProfileLinkChanges) {
  const calls = jest.fn((_event: string, _attrs: Record<string, unknown>) => {})
  const ax = {metric: calls} as unknown as ReturnType<typeof useAnalytics>
  const before = [
    {url: 'https://ko-fi.com/alice', uri: 'at://old'},
    {url: 'https://example.test/unchanged', title: 'old'},
  ] as ProfileLink[]
  const after = [
    {url: 'https://example.test/unchanged', title: 'new'},
    {url: 'https://patreon.com/alice', uri: 'at://new'},
    {url: 'https://example.test/new'},
  ] as ProfileLink[]
  log(ax, before, after)
  expect(calls.mock.calls).toEqual([
    [
      'profile:links:add',
      {linkUri: 'at://new', domain: 'patreon.com', supportProvider: 'Patreon'},
    ],
    [
      'profile:links:add',
      {linkUri: undefined, domain: 'example.test', supportProvider: undefined},
    ],
    [
      'profile:links:remove',
      {linkUri: 'at://old', domain: 'ko-fi.com', supportProvider: 'Ko-fi'},
    ],
  ])
  expect(Object.hasOwn(calls.mock.calls[1][1], 'linkUri')).toBe(true)
  expect(Object.hasOwn(calls.mock.calls[1][1], 'supportProvider')).toBe(true)
  return calls.mock.calls
}
async function destinationCases(C: typeof LinkDestination) {
  const output = []
  for (const url of [
    'https://www.example.test/path/?q=1#fragment',
    'not a url',
    'https://例え.テスト/%E3%81%82/',
    'https://example.test/',
    'https://sub.example.test/a//',
  ]) {
    const tree = await renderAsync(<C url={url} />)
    output.push(json(tree))
    if (url.startsWith('https://www.')) {
      expect(tree.getByText('example.test')).toBeTruthy()
      expect(tree.getByText('example.test/path?q=1')).toBeTruthy()
    } else if (url === 'not a url') expect(tree.getByText(url)).toBeTruthy()
    await tree.unmountAsync()
  }
  return output
}
async function faviconCases(M: typeof favicon) {
  reset()
  const icon = {
    $type: 'blob' as const,
    ref: parseCid(
      'bafkreibq3lmclwphfiidatqr3jkvwrrxpcj3k27kb2zyx4gd4wngevqmta',
    ),
    mimeType: 'image/png',
    size: 1024,
  }
  expect(
    M.linkFaviconUrl(
      {
        url: 'https://example.test',
        iconUrl: 'https://cdn.example.test/favicon.png',
        icon,
      },
      undefined,
    ),
  ).toBe('https://cdn.example.test/favicon.png')
  expect(
    M.linkFaviconUrl({url: 'https://example.test', icon}, 'did:plc:alice'),
  ).toBe(
    'https://cdn.bsky.app/img/avatar_thumbnail/plain/did:plc:alice/bafkreibq3lmclwphfiidatqr3jkvwrrxpcj3k27kb2zyx4gd4wngevqmta@png',
  )
  expect(
    M.linkFaviconUrl({url: 'https://example.test', icon}, undefined),
  ).toBeUndefined()
  expect(
    M.linkFaviconUrl({url: 'https://example.test'}, 'did:plc:alice'),
  ).toBeUndefined()
  const tree = await renderAsync(
    <M.LinkFavicon
      uri="https://example.test/1"
      size={18}
      fallback={<MockText>fallback</MockText>}
    />,
  )
  expect(tree.getByTestId('favicon-image')).toBeTruthy()
  const props = mockImage.mock.lastCall![0]
  expect(props.source).toEqual({uri: 'https://example.test/1'})
  expect(props.style).toEqual({width: 18, height: 18, borderRadius: 3})
  expect(props.accessibilityIgnoresInvertColors).toBe(true)
  act(() => (props.onError as () => void)())
  expect(tree.getByText('fallback')).toBeTruthy()
  await tree.rerenderAsync(
    <M.LinkFavicon
      uri="https://example.test/2"
      size={18}
      fallback={<MockText>fallback</MockText>}
    />,
  )
  expect(tree.getByText('fallback')).toBeTruthy()
  expect(tree.queryByTestId('favicon-image')).toBeNull()
  const output = json(tree)
  await tree.unmountAsync()
  const slot = await renderAsync(
    <M.ButtonFavicon uri="https://example.test/button" />,
  )
  expect(mockImage.mock.lastCall![0].style).toEqual({
    width: 16,
    height: 16,
    borderRadius: 16 / 6,
  })
  const slotOutput = json(slot)
  await slot.unmountAsync()
  return {output, slotOutput}
}
async function dragCases(C: typeof DragHandle) {
  reset()
  const tree = await renderAsync(<C />)
  const plain = mockIcon.mock.lastCall![0]
  expect(plain.width).toBe(14)
  expect(plain.style).toEqual([{marginLeft: -2}, mockAtoms.text_contrast_low])
  await tree.rerenderAsync(<C onGreen />)
  const green = mockIcon.mock.lastCall![0]
  expect(green.style).toEqual([{marginLeft: -2}, {color: '#fff', opacity: 0.7}])
  await tree.unmountAsync()
  return [plain, green]
}
function logoCases(M: typeof logos) {
  const icons = supportProviders.map(provider => M.linkIcon(provider))
  const other = M.linkIcon(undefined)
  const props = {
    provider: supportProviders[0],
    size: 'lg' as const,
    style: {color: '#fff'},
    accessibilityLabel: 'logo',
  }
  const element = M.ProviderLogo(props)
  expect(element.type).toBe(icons[0])
  expect(element.props).toEqual({
    size: 'lg',
    style: {color: '#fff'},
    accessibilityLabel: 'logo',
  })
  expect(M.ProviderLogo({...props, provider: undefined}).type).toBe(other)
  expect(
    M.linkIcon({
      ...supportProviders[0],
      logo: 'unknown',
    } as unknown as SupportProvider),
  ).toBeUndefined()
  return {icons, other}
}
async function supportedCases(
  C: typeof SupportedSitesDialog,
  locale: 'en' | 'de',
) {
  reset(locale)
  const control = {close: mockClose, open: jest.fn()} as unknown as Parameters<
    typeof C
  >[0]['control']
  const tree = await renderAsync(
    <I18nProvider i18n={i18n}>
      <C control={control} />
    </I18nProvider>,
  )
  expect(mockOuter).toHaveBeenCalledWith({fullHeight: true})
  const labels = [...new Set(supportProviders.map(p => p.name))].sort((a, b) =>
    a.localeCompare(b, locale),
  )
  for (const label of labels) expect(tree.getAllByText(label)).toHaveLength(1)
  const output = json(tree)
  const serialized = JSON.stringify(output)
  const positions = labels.map(label =>
    serialized.indexOf(JSON.stringify(label)),
  )
  expect(positions.every((p, i) => i === 0 || p > positions[i - 1])).toBe(true)
  await tree.unmountAsync()
  return output
}
async function hoverCases(
  Native: typeof LinkHoverPreview,
  Web: typeof LinkHoverPreview,
) {
  reset()
  const child = <MockText>pill</MockText>
  const native = await renderAsync(
    <Native url="https://example.test">{child}</Native>,
  )
  expect(native.getByText('pill')).toBeTruthy()
  expect(mockTooltip).not.toHaveBeenCalled()
  const nativeOutput = json(native)
  await native.unmountAsync()
  const web = await renderAsync(
    <Web url="https://example.test/path">{child}</Web>,
  )
  expect(web.getByText('example.test')).toBeTruthy()
  expect(mockTooltip).toHaveBeenCalledWith('provider', {delayDuration: 200})
  expect(mockTooltip).toHaveBeenCalledWith('trigger', {asChild: true})
  expect(mockTooltip).toHaveBeenCalledWith('arrow', {
    width: 12,
    height: 6,
    fill: '#fff',
  })
  expect(mockTooltip).toHaveBeenCalledWith(
    'content',
    expect.objectContaining({
      side: 'top',
      sideOffset: 4,
      collisionPadding: 16,
      style: expect.objectContaining({
        maxWidth: 360,
        boxShadow: '0 0 24px #000:0.2',
        borderColor: undefined,
      }),
    }),
  )
  const result = {
    native: nativeOutput,
    web: json(web),
    controls: [...mockTooltip.mock.calls],
  }
  await web.unmountAsync()
  return result
}
test('palette and saved add/remove metrics preserve original behavior', () => {
  paletteCases(useSupportPalette)
  metricsCases(logProfileLinkChanges)
})
test('real destination rendering and favicon fallback preserve original behavior', async () => {
  reset()
  await destinationCases(LinkDestination)
  await faviconCases(favicon)
  await dragCases(DragHandle)
})
test('provider logos preserve every actual component identity and open props', () => {
  const {icons} = logoCases(logos)
  expect(icons.every(Boolean)).toBe(true)
  expect(new Set(icons).size).toBe(35)
})
test.each(['en', 'de'] as const)(
  'supported site list preserves original behavior (%s)',
  async locale => {
    await supportedCases(SupportedSitesDialog, locale)
  },
)
test('native pass-through and real web hover structure preserve original behavior', async () => {
  const web = jest.requireActual<
    typeof import('./components/LinkHoverPreview')
  >('./components/LinkHoverPreview.web.res.js').LinkHoverPreview
  await hoverCases(LinkHoverPreview, web)
})
