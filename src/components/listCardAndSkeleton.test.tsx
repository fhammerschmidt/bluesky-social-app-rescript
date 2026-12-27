import {type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as FeedCard from './FeedCard'
import {FeedCardListSkeleton, FeedCardSkeleton} from './FeedCardSkeleton'
import * as ListCard from './ListCard'

const curate = 'app.bsky.graph.defs#curatelist'
const modlist = 'app.bsky.graph.defs#modlist'
const extraKey = Symbol('extra')
const mockCreator = {did: 'did:plc:creator', handle: 'Creator.TEST'}
const mockView = {
  uri: 'at://did:plc:creator/app.bsky.graph.list/list123',
  creator: mockCreator,
  purpose: curate,
  name: 'My list',
  avatar: 'avatar.png',
  description: 'description',
  cid: 'cid',
  listItemCount: 0,
  indexedAt: '2026-01-01T00:00:00Z',
  extra: Symbol('sdk-extra'),
}
const mockOptions = {opaque: Symbol('moderation')}
const mockUi = {opaque: Symbol('ui')}
const mockDecision = {ui: jest.fn((_context: string) => mockUi)}
const mockModerate = jest.fn(
  (_view: unknown, _options: unknown) => mockDecision,
)
const mockQueryClient = {opaque: Symbol('query-client')}
const mockPrecache = jest.fn((_client: unknown, _view: unknown) => {})
let mockAccount: typeof mockCreator | undefined = mockCreator
let mockModerationOptions: typeof mockOptions | undefined = mockOptions
const mockLink = jest.fn((_props: Record<PropertyKey, unknown>) => {})
const mockHider = jest.fn((_props: Record<string, unknown>) => {})
const mockSave = jest.fn((_props: Record<string, unknown>) => {})
const mockSkeleton = jest.fn(
  (_kind: string, _props: Record<string, unknown>) => {},
)

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, name) => ({[String(name)]: true})}),
  useTheme: () => ({
    atoms: {
      border_contrast_low: {borderColor: 'low'},
      text_contrast_medium: {color: 'medium'},
    },
  }),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOptions,
}))
jest.mock('@bsky/sdk/moderation', () => ({
  ...jest.requireActual<object>('@bsky/sdk/moderation'),
  moderateUserList: (view: unknown, options: unknown) =>
    mockModerate(view, options),
}))
jest.mock('@tanstack/react-query', () => ({
  ...jest.requireActual<object>('@tanstack/react-query'),
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/state/queries/feedSourceInfo', () => ({
  precacheList: (client: unknown, view: unknown) => mockPrecache(client, view),
}))
jest.mock('#/components/FeedCard', () => {
  const components = {
    Avatar: ({src}: {src: string}) => <MockText>{src}</MockText>,
    AvatarPlaceholder: () => <MockText>avatar placeholder</MockText>,
    Description: ({description}: {description: string}) => (
      <MockText>{description}</MockText>
    ),
    Header: ({children}: {children: ReactNode}) => (
      <MockView>{children}</MockView>
    ),
    Outer: ({children}: {children: ReactNode}) => (
      <MockView>{children}</MockView>
    ),
    SaveButton: (props: Record<string, unknown>) => {
      mockSave(props)
      return <MockText>save</MockText>
    },
    TitleAndBylinePlaceholder: () => <MockText>title placeholder</MockText>,
  }
  return {
    ...components,
    CardAvatar$make: components.Avatar,
    CardOuter$make: components.Outer,
    CardHeader$make: components.Header,
  }
})
jest.mock('#/components/Link', () => ({
  Link: (
    props: Record<PropertyKey, unknown> & {
      children: ReactNode | (() => ReactNode)
    },
  ) => {
    mockLink(props)
    return (
      <MockView>
        {typeof props.children === 'function'
          ? props.children()
          : props.children}
      </MockView>
    )
  },
}))
jest.mock('#/components/moderation/Hider', () => ({
  Outer: (props: Record<string, unknown> & {children: ReactNode}) => {
    mockHider(props)
    return <MockView>{props.children}</MockView>
  },
  Mask: ({children}: {children: ReactNode}) => <MockView>{children}</MockView>,
  Content: ({children}: {children: ReactNode}) => (
    <MockView>{children}</MockView>
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: {children: ReactNode}) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Skeleton', () => {
  const components = {
    Row: (props: Record<string, unknown> & {children: ReactNode}) => {
      mockSkeleton('row', props)
      return <MockView>{props.children}</MockView>
    },
    Col: (props: Record<string, unknown> & {children: ReactNode}) => {
      mockSkeleton('col', props)
      return <MockView>{props.children}</MockView>
    },
    Block: (props: Record<string, unknown>) => {
      mockSkeleton('block', props)
      return <MockView />
    },
    Text: (props: Record<string, unknown>) => {
      mockSkeleton('text', props)
      return <MockView />
    },
  }
  return {
    ...components,
    RowView$make: components.Row,
    Column$make: components.Col,
    Box$make: components.Block,
    TextLine$make: components.Text,
  }
})

const element = (children: ReactNode) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
type View = Parameters<typeof ListCard.Default>[0]['view']
const view = mockView as unknown as View
const props = {view, showPinButton: true, testID: 'card'}

beforeEach(() => {
  jest.clearAllMocks()
  mockAccount = mockCreator
  mockModerationOptions = mockOptions
  i18n.loadAndActivate({locale: 'en', messages: en})
})

test('shares exact FeedCard exports and raw SDK record with original moderation and precache', async () => {
  for (const key of [
    'Avatar',
    'AvatarPlaceholder',
    'Description',
    'Header',
    'Outer',
    'SaveButton',
    'TitleAndBylinePlaceholder',
  ] as const)
    expect(ListCard[key]).toBe(FeedCard[key])
  const rendered = await renderAsync(element(<ListCard.Default {...props} />))
  expect(mockModerate).toHaveBeenLastCalledWith(mockView, mockOptions)
  expect(mockModerate.mock.lastCall?.[0]).toBe(mockView)
  expect(mockDecision.ui).toHaveBeenLastCalledWith('contentView')
  expect(mockPrecache).toHaveBeenLastCalledWith(mockQueryClient, mockView)
  expect(mockPrecache.mock.lastCall?.[1]).toBe(mockView)
  expect(mockSave.mock.lastCall?.[0].view).toBe(mockView)
  expect(mockSave.mock.lastCall?.[0].pin).toBe(true)
  expect(mockHider.mock.lastCall?.[0].modui).toBe(mockUi)
  expect(mockHider.mock.lastCall?.[0].allowOverride).toBe(true)
  expect(mockLink.mock.lastCall?.[0]).toMatchObject({
    to: '/profile/Creator.TEST/lists/list123',
    label: 'My list',
    testID: 'card',
    showPinButton: true,
  })
  expect(rendered.getByText('My list')).toBeTruthy()
  expect(rendered.getByText('description')).toBeTruthy()
  await rendered.unmountAsync()
})

test('modlist skips pin; absent options skip moderation and non-self cannot override', async () => {
  mockModerationOptions = undefined
  mockAccount = {did: 'did:plc:other', handle: 'other.test'}
  const other = {...view, purpose: modlist}
  const rendered = await renderAsync(
    element(<ListCard.Default {...props} view={other} />),
  )
  expect(mockModerate).not.toHaveBeenCalled()
  expect(mockSave).not.toHaveBeenCalled()
  expect(mockHider.mock.lastCall?.[0].modui).toBeUndefined()
  expect(mockHider.mock.lastCall?.[0].allowOverride).toBe(false)
  expect(rendered.getByText(/Moderation list by/)).toBeTruthy()
  await rendered.unmountAsync()
})

test('render-prop forwarding preserves identity, rest override precedence and href fallback', async () => {
  const handleless = {
    ...view,
    creator: {...view.creator, handle: ''},
  } as unknown as View
  expect(ListCard.createProfileListHref({list: handleless})).toBe(
    '/profile/did:plc:creator/lists/list123',
  )
  const child = () => <MockText>callback content</MockText>
  const open = {
    view: handleless,
    children: child,
    label: 'override',
    to: '/override',
    [extraKey]: Symbol('marker'),
  }
  const rendered = await renderAsync(element(<ListCard.Link {...open} />))
  expect(mockLink.mock.lastCall?.[0].children).toBe(child)
  expect(mockLink.mock.lastCall?.[0].label).toBe('override')
  expect(mockLink.mock.lastCall?.[0].to).toBe('/override')
  expect(mockLink.mock.lastCall?.[0]).not.toHaveProperty('view')
  expect(mockLink.mock.lastCall?.[0][extraKey]).toBe(open[extraKey])
  expect(rendered.getByText('callback content')).toBeTruthy()
  await rendered.unmountAsync()
})

test('missing creator preserves undefined override flags and localized hidden label', async () => {
  i18n.loadAndActivate({locale: 'de', messages: de})
  const rendered = await renderAsync(
    element(<ListCard.TitleAndByline title="Name" />),
  )
  expect(mockHider.mock.lastCall?.[0].allowOverride).toBeUndefined()
  expect(
    mockHider.mock.lastCall?.[0].isContentVisibleInitialState,
  ).toBeUndefined()
  expect(rendered.getByText('Name')).toBeTruthy()
  expect(rendered.getByText('Ausgeblendete Liste')).toBeTruthy()
  await rendered.unmountAsync()
})

test('skeleton list renders ten alternating width cards with avatar dimensions', async () => {
  const rendered = await renderAsync(element(<FeedCardListSkeleton />))
  const blocks = mockSkeleton.mock.calls.filter(([kind]) => kind === 'block')
  expect(blocks).toHaveLength(10)
  expect(blocks[0]?.[1].style).toEqual([
    {rounded_sm: true},
    {width: 36, height: 36},
  ])
  const text = mockSkeleton.mock.calls.filter(([kind]) => kind === 'text')
  expect(text).toHaveLength(40)
  expect(text[0]?.[1].style).toEqual([
    {text_sm: true},
    {font_semi_bold: true},
    {width: '45%'},
  ])
  expect(text[4]?.[1].style).toEqual([
    {text_sm: true},
    {font_semi_bold: true},
    {width: '55%'},
  ])
  await rendered.unmountAsync()
})

test('skeleton optional description and border keep native style shape', async () => {
  const style = {padding: 7}
  const rendered = await renderAsync(
    element(
      <FeedCardSkeleton
        index={1}
        style={style}
        showDescription={false}
        showTopBorder={false}
      />,
    ),
  )
  expect(
    mockSkeleton.mock.calls.filter(([kind]) => kind === 'text'),
  ).toHaveLength(2)
  const views = rendered.UNSAFE_getAllByType(MockView)
  expect(views[0]?.props.style).toEqual([
    {p_lg: true},
    {gap_md: true},
    false,
    style,
  ])
  await rendered.unmountAsync()
})

test('raw null creator and border survive nullable JS boundaries', async () => {
  const title = {title: 'Name', creator: null} as unknown as Parameters<
    typeof ListCard.TitleAndByline
  >[0]
  const skeleton = {showTopBorder: null} as unknown as Parameters<
    typeof FeedCardSkeleton
  >[0]
  const rendered = await renderAsync(
    element(
      <>
        <ListCard.TitleAndByline {...title} />
        <FeedCardSkeleton {...skeleton} />
      </>,
    ),
  )
  expect(mockHider.mock.lastCall?.[0].allowOverride).toBeNull()
  expect(mockHider.mock.lastCall?.[0].isContentVisibleInitialState).toBeNull()
  const views = rendered.UNSAFE_getAllByType(MockView)
  expect(
    views.some(v => Array.isArray(v.props.style) && v.props.style[2] === null),
  ).toBe(true)
  await rendered.unmountAsync()
})
