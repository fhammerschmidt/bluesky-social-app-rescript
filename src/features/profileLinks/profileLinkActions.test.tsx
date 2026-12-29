import {type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync, renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import * as pill from './components/LinkPill'
import {LinkPreviewSheet} from './components/LinkPreviewSheet'
import * as report from './components/ReportLinkDialog'
import {type ProfileLink} from './profileLinkTypes'

const mockTrace: unknown[][] = []
const mockButton = jest.fn(
  (_kind: string, _props: Record<string, unknown>) => {},
)
const mockImage = jest.fn((_props: Record<string, unknown>) => {})
const mockReportDialog = jest.fn((_props: Record<string, unknown>) => {})
const mockCopy = jest.fn((_value: string): Promise<unknown> =>
  Promise.resolve(undefined),
)
const mockClose = jest.fn((callback?: () => void) => {
  mockTrace.push(['close'])
  mockCloseCallback = callback
})
let mockCloseCallback: (() => void) | undefined
const mockReportOpen = jest.fn(() => {
  mockTrace.push(['report-open'])
})
const mockControl = {close: mockClose, open: jest.fn()}
const mockReportControl = {close: jest.fn(), open: mockReportOpen}
const mockTheme = {
  name: 'light',
  palette: {
    positive_600: '#060',
    positive_400: '#040',
    positive_700: '#070',
    positive_300: '#030',
    positive_25: '#252',
    positive_100: '#100',
    white: '#fff',
  },
  atoms: {
    text: {color: '#111'},
    text_contrast_low: {color: '#999'},
    text_contrast_medium: {color: '#555'},
    text_contrast_high: {color: '#333'},
    border_contrast_low: {borderColor: '#aaa'},
    bg_contrast_25: {backgroundColor: '#eee'},
  },
}
let mockLinks: ProfileLink[] = []
let mockWeb = false

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  web: (style: unknown) => (mockWeb ? style : undefined),
}))
jest.mock('#/components/icons/TEMPLATE', () => {
  function factory() {
    return function Icon() {
      return null
    }
  }
  return {
    createSinglePathSVG: factory,
    createMultiPathSVG: factory,
    createSVG: factory,
  }
})
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    ...props
  }: {
    children:
      ReactNode | ((state: {hovered: boolean; pressed: boolean}) => ReactNode)
    testID?: string
    label: string
    onPress?: () => void
  }) => {
    'use no memo'
    mockButton('button', props)
    return (
      <MockPressable
        testID={props.testID}
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {typeof children === 'function'
          ? children({hovered: false, pressed: true})
          : children}
      </MockPressable>
    )
  },
  ButtonIcon: () => <MockText>button-icon</MockText>,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  Link: ({
    children,
    ...props
  }: PropsWithChildren<{
    testID?: string
    label: string
    onPress?: () => void
  }>) => {
    'use no memo'
    mockButton('link', props)
    return (
      <MockPressable
        testID={props.testID}
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {children}
      </MockPressable>
    )
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren) => (
    <MockText {...props}>{children}</MockText>
  ),
}))
jest.mock('expo-image', () => ({
  Image: (props: Record<string, unknown>) => {
    'use no memo'
    mockImage(props)
    return <MockView testID="favicon-image" />
  },
}))
jest.mock('#/components/Dialog', () => ({
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: () => null,
  Close: () => null,
  useDialogContext: () => mockControl,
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
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    useReportDialogControl: () => mockReportControl,
    ReportDialog: (props: Record<string, unknown>) => {
      'use no memo'
      mockReportDialog(props)
      return <MockView testID="actual-report-dialog" />
    },
  }
  return {...mock, make: mock.ReportDialog}
})
jest.mock('#/features/profileLinks/profileLinksState', () => ({
  useProfileViewLinks: () => mockLinks,
}))
jest.mock('expo-clipboard', () => ({
  setStringAsync: (value: string) => mockCopy(value),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => {
    mockTrace.push(['toast', ...args])
  },
}))

const support = {
  url: 'https://ko-fi.com/alice',
  uri: 'at://did:plc:alice/app.bsky.actor.link/support',
  cid: 'cid',
} as ProfileLink
const regular = {
  url: 'https://example.test/abc',
  title: 'Example',
  iconUrl: 'https://cdn.example.test/favicon.png',
  uri: 'at://did:plc:alice/app.bsky.actor.link/regular',
  cid: 'cid2',
} as ProfileLink
const bare = {url: 'https://elsewhere.test/'} as ProfileLink

function reset(locale: 'en' | 'de') {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockCloseCallback = undefined
  mockCopy.mockReset()
  mockCopy.mockResolvedValue(undefined)
  mockLinks = [support, regular, bare, {...bare, uri: 'at://partial'}]
  mockWeb = locale === 'de'
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
}
function wrapper(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function json(tree: {toJSON: () => unknown}) {
  return JSON.parse(JSON.stringify(tree.toJSON()))
}
function buttonProps() {
  return mockButton.mock.lastCall![1]
}
async function pillCases(M: typeof pill, locale: 'en' | 'de') {
  reset(locale)
  expect(M.linkLabel({...regular, title: ''})).toBe('example.test')
  expect(M.linkLabel(regular)).toBe('Example')
  const onPress = jest.fn()
  const onLongPress = jest.fn()
  const action = jest.fn()
  const a11yActions = {
    accessibilityActions: [{name: 'move', label: 'Move'}],
    onAccessibilityAction: action,
  }
  const tree = await renderAsync(
    wrapper(
      <M.ProfileLinkPill
        link={support}
        opensLink
        arrow
        onPress={onPress}
        onLongPress={onLongPress}
        a11yActions={a11yActions}
        hint="hint"
      />,
    ),
  )
  expect(mockButton.mock.lastCall?.[0]).toBe('link')
  const props = buttonProps()
  expect(props).toEqual(
    expect.objectContaining({
      to: support.url,
      shouldProxy: true,
      rel: 'me noopener noreferrer',
      label: 'Open ko-fi.com',
      color: 'primary',
      hoverStyle: {backgroundColor: '#070'},
      onPress,
      onLongPress,
      accessibilityHint: 'hint',
      onAccessibilityAction: action,
    }),
  )
  expect(props.accessibilityActions).toBe(a11yActions.accessibilityActions)
  expect(props.style).toEqual([
    {paddingVertical: 6, paddingLeft: 10, paddingRight: 10},
    {backgroundColor: '#060'},
  ])
  expect(
    tree.getByText(
      locale === 'en' ? 'Support on Ko-fi' : 'Auf Ko-fi unterstützen',
    ),
  ).toBeTruthy()
  const output = [{ui: json(tree), props}]
  await tree.rerenderAsync(
    wrapper(
      <M.ProfileLinkPill link={regular} handle label="" onPress={onPress} />,
    ),
  )
  expect(mockButton.mock.lastCall?.[0]).toBe('button')
  expect(buttonProps().label).toBe('')
  expect(buttonProps().color).toBe('secondary')
  expect(Object.hasOwn(buttonProps(), 'hoverStyle')).toBe(true)
  expect(buttonProps().hoverStyle).toBeUndefined()
  expect(tree.getByTestId('favicon-image')).toBeTruthy()
  const image = mockImage.mock.lastCall![0]
  act(() => (image.onError as () => void)())
  expect(tree.queryByTestId('favicon-image')).toBeNull()
  await tree.rerenderAsync(
    wrapper(
      <M.ProfileLinkPill
        link={{...regular, iconUrl: 'https://cdn.example.test/other.png'}}
      />,
    ),
  )
  expect(tree.getByTestId('favicon-image')).toBeTruthy()
  expect(mockImage.mock.lastCall![0].source).toEqual({
    uri: 'https://cdn.example.test/other.png',
  })
  output.push({ui: json(tree), props: buttonProps()})
  await tree.unmountAsync()
  // Function identity was explicitly checked against this render's callbacks;
  // strip functions only after that assertion for structural differential.
  return output.map(x => ({
    ui: x.ui,
    props: Object.fromEntries(
      Object.entries(x.props).filter(([, v]) => typeof v !== 'function'),
    ),
  }))
}
async function previewCases(C: typeof LinkPreviewSheet, locale: 'en' | 'de') {
  reset(locale)
  const control = mockControl as unknown as Parameters<typeof C>[0]['control']
  const onOpen = jest.fn((_link: ProfileLink, _event: unknown) => {})
  const onReport = jest.fn(() => {
    mockTrace.push(['on-report'])
  })
  const tree = await renderAsync(
    wrapper(
      <C
        control={control}
        link={regular}
        onOpen={onOpen}
        onReport={onReport}
      />,
    ),
  )
  const open = mockButton.mock.calls.find(
    ([, p]) => p.testID === 'profileLinkPreviewOpenBtn',
  )![1]
  const copy = mockButton.mock.calls.find(
    ([, p]) => p.testID === 'profileLinkPreviewCopyBtn',
  )![1]
  const reportBtn = mockButton.mock.calls.find(
    ([, p]) => p.testID === 'profileLinkPreviewReportBtn',
  )![1]
  const event = {nativeEvent: {pageX: 1}}
  act(() => (open.onPress as (e: unknown) => void)(event))
  expect(mockTrace).toEqual([['close']])
  expect(onOpen).not.toHaveBeenCalled()
  act(() => mockCloseCallback?.())
  expect(onOpen.mock.lastCall?.[0]).toBe(regular)
  expect(onOpen.mock.lastCall?.[1]).toBe(event)
  mockTrace.length = 0
  mockCloseCallback = undefined
  const deferred = Promise.withResolvers<unknown>()
  mockCopy.mockReturnValueOnce(deferred.promise)
  act(() => (copy.onPress as () => void)())
  expect(mockCopy).toHaveBeenLastCalledWith(regular.url)
  expect(mockTrace).toEqual([])
  await act(async () => {
    deferred.resolve(true)
    await deferred.promise
  })
  expect(mockTrace).toEqual([['close']])
  act(() => mockCloseCallback?.())
  expect(mockTrace.at(-1)).toEqual([
    'toast',
    locale === 'en' ? 'Link copied' : 'Link kopiert',
    {type: 'success'},
  ])
  act(() => (reportBtn.onPress as () => void)())
  expect(mockClose.mock.lastCall?.[0]).toBe(onReport)
  expect(onReport).not.toHaveBeenCalled()
  act(() => mockCloseCallback?.())
  expect(mockTrace.at(-1)).toEqual(['on-report'])
  const output = {ui: json(tree), trace: [...mockTrace]}
  await tree.rerenderAsync(
    wrapper(<C control={control} link={regular} onOpen={onOpen} />),
  )
  expect(tree.queryByTestId('profileLinkPreviewReportBtn')).toBeNull()
  await tree.rerenderAsync(
    wrapper(<C control={control} link={null} onOpen={onOpen} />),
  )
  expect(tree.queryByTestId('profileLinkPreviewOpenBtn')).toBeNull()
  await tree.unmountAsync()
  return output
}
async function reportCases(M: typeof report, locale: 'en' | 'de') {
  reset(locale)
  const profile = {
    did: 'did:plc:alice',
    handle: 'alice.example',
  } as app.bsky.actor.defs.ProfileViewDetailed
  const h = renderHook(() => M.useReportableProfileLinks(profile))
  expect(h.result.current).toEqual([support, regular])
  h.unmount()
  const control = mockControl as unknown as Parameters<
    typeof M.ReportLinkDialog
  >[0]['control']
  const tree = await renderAsync(
    wrapper(
      <M.ReportLinkDialog control={control} links={[support, regular]} />,
    ),
  )
  expect(mockReportDialog.mock.lastCall?.[0].subject).toEqual({
    $type: 'app.bsky.actor.defs#profileLinkView',
    uri: support.uri,
    cid: support.cid,
    url: support.url,
  })
  expect(mockReportDialog.mock.lastCall?.[0].control).toBe(mockReportControl)
  const rows = tree.getAllByTestId('profileLinkReportPickerItem')
  expect(rows).toHaveLength(2)
  const row = mockButton.mock.calls.filter(
    ([, p]) => p.testID === 'profileLinkReportPickerItem',
  )[1][1]
  act(() => (row.onPress as () => void)())
  expect(mockTrace).toEqual([['close']])
  expect(mockReportOpen).not.toHaveBeenCalled()
  act(() => mockCloseCallback?.())
  expect(mockReportOpen).toHaveBeenCalledTimes(1)
  expect(mockReportDialog.mock.lastCall?.[0].subject).toEqual({
    $type: 'app.bsky.actor.defs#profileLinkView',
    uri: regular.uri,
    cid: regular.cid,
    url: regular.url,
  })
  const output = {
    ui: json(tree),
    trace: [...mockTrace],
    subject: mockReportDialog.mock.lastCall?.[0].subject,
  }
  await tree.unmountAsync()
  const empty = await renderAsync(
    wrapper(<M.ReportLinkDialog control={control} links={[bare]} />),
  )
  expect(empty.queryByTestId('actual-report-dialog')).toBeNull()
  await empty.unmountAsync()
  return output
}
test.each(['en', 'de'] as const)(
  'pill, preview and report preserve rendering and callback ordering (%s)',
  async locale => {
    await pillCases(pill, locale)
    await previewCases(LinkPreviewSheet, locale)
    await reportCases(report, locale)
  },
)
