import {type ComponentType, type ReactNode} from 'react'
import {Text} from 'react-native'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import * as actualCard from '#/components/LabelingServiceCard'
import {type app} from '#/lexicons'
import {Screen as actualScreen} from './VerificationSettings'

const mockInteraction = {hovered: true, pressed: false, focused: false}
type Captured = Record<string, unknown> & {
  children?: ReactNode | ((state: typeof mockInteraction) => ReactNode)
}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockMutate = jest.fn()
const mockMetric = jest.fn()
const mockAnalytics = {metric: mockMetric}
const mockGutters = jest.fn((_kind: string[]) => ({
  paddingLeft: 20,
  paddingRight: 20,
}))
const mockQuery = jest.fn()
let mockPending = false
let mockPreferences: {verificationPrefs: {hideBadges: boolean}} | undefined
const labeler = {
  uri: 'at://did:plc:labels/app.bsky.labeler.service/self',
  cid: 'bafyreigh2akiscaildc2w453mjxcn6dc5mqsg3qkbn5wyr3oz5lxubulza',
  creator: {
    did: 'did:plc:labels',
    handle: 'labels.example',
    displayName: 'Example Labeler',
    description: 'Original rich description',
    avatar: 'https://example.test/avatar.jpg',
  },
  policies: {labelValues: []},
  likeCount: 2,
  indexedAt: '2020-01-01T00:00:00Z',
} satisfies app.bsky.labeler.defs.LabelerViewDetailed
let mockData: app.bsky.labeler.defs.LabelerViewDetailed | undefined
let mockError: Error | null
let mockLoading = false
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#345'},
    text_contrast_low: {color: '#567'},
  },
}
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(
      View,
      {testID: typeof props.testID === 'string' ? props.testID : kind},
      typeof props.children === 'function'
        ? props.children(mockInteraction)
        : props.children,
    )
  }
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  useGutters: (kind: string[]) => mockGutters(kind),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockPreferences}),
  useSetVerificationPrefsMutation: () => ({
    mutate: mockMutate,
    isPending: mockPending,
  }),
}))
jest.mock('#/state/queries/labeler', () => ({
  useLabelerInfoQuery: (input: unknown) => {
    mockQuery(input)
    return {isLoading: mockLoading, data: mockData, error: mockError}
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: mockComponent('avatar'),
}))
jest.mock('#/components/RichText', () => ({RichText: mockComponent('rich')}))
jest.mock('#/components/Link', () => ({
  Link: mockComponent('link'),
  InlineLinkText: mockComponent('inline'),
}))
jest.mock('#/components/icons/SvgIconFlag', () => ({
  Flag_Stroke2_Corner0_Rounded: mockComponent('flag'),
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: mockComponent('chevron'),
}))
jest.mock('#/components/icons/SvgIconCircleCheck', () => ({
  CircleCheck_Stroke2_Corner0_Rounded: mockComponent('circle'),
}))
jest.mock('#/components/Layout', () => ({
  Screen: mockComponent('screen'),
  Content: mockComponent('layoutContent'),
  Header: {
    Outer: mockComponent('header'),
    BackButton: mockComponent('back'),
    Content: mockComponent('headerContent'),
    TitleText: mockComponent('title'),
    Slot: mockComponent('slot'),
  },
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: mockComponent('admonition'),
}))
jest.mock('#/components/forms/Toggle', () => ({
  Item: mockComponent('toggle'),
  Platform: mockComponent('platform'),
}))
jest.mock('#/components/Loader', () => ({Loader: mockComponent('loader')}))
jest.mock('#/screens/Settings/components/SettingsList', () => {
  const Container = mockComponent('container'),
    Item = mockComponent('item'),
    ItemIcon = mockComponent('itemIcon'),
    ItemText = mockComponent('itemText')
  return {
    Container,
    Item,
    ItemIcon,
    ItemText,
    ContainerComponent$make: Container,
    ItemComponent$make: Item,
    ItemIconComponent$make: ItemIcon,
    ItemTextComponent$make: ItemText,
  }
})
function last(kind: string) {
  const result = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(result).toBeDefined()
  return result![1]
}
function wrapped(children: ReactNode, locale = i18n) {
  return <I18nProvider i18n={locale}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockLoading = false
  mockData = undefined
  mockError = null
  mockPreferences = undefined
  mockPending = false
  i18n.loadAndActivate({locale: 'en', messages: {}})
})
describe('labeler card and verification settings', () => {
  const Card = actualCard,
    Screen = actualScreen
  it('labeler card keeps avatar, rich text, labeler title, likes and navigation route', () => {
    const {Default, Link} = Card
    render(
      wrapped(
        <Link labeler={labeler}>
          <Default labeler={labeler} style={{opacity: 0.7}} />
        </Link>,
      ),
    )
    expect(last('link').to).toEqual({
      screen: 'Profile',
      params: {name: labeler.creator.did},
    })
    expect(last('link').label).toBe(
      'View the labeling service provided by @labels.example',
    )
    expect(last('avatar')).toMatchObject({
      type: 'labeler',
      size: 40,
      avatar: labeler.creator.avatar,
    })
    expect(last('rich').value).toBe(labeler.creator.description)
    expect(screen.getByText('Example Labeler')).toBeTruthy()
    expect(screen.getByText('Liked by 2 users')).toBeTruthy()
    expect(last('chevron').size).toBe('md')
  })
  it('link forwards render-prop identity and actual interaction object unmodified', () => {
    const {Link} = Card
    const renderChild = jest.fn((_state: unknown) => (
      <Text>Rendered child</Text>
    ))
    render(wrapped(<Link labeler={labeler}>{renderChild}</Link>))
    expect(last('link').children).toBe(renderChild)
    expect(renderChild).toHaveBeenCalledWith(mockInteraction)
    expect(renderChild.mock.calls[0][0]).toBe(mockInteraction)
    expect(screen.getByText('Rendered child')).toBeTruthy()
  })
  it('falls back to handle and omits zero likes; regional notice renders exact icon and copy', () => {
    const {Default, RegionalNotice} = Card
    render(
      wrapped(
        <>
          <Default
            labeler={{
              ...labeler,
              creator: {
                ...labeler.creator,
                displayName: undefined,
                description: undefined,
                avatar: undefined,
              },
              likeCount: 0,
            }}
          />
          <RegionalNotice />
        </>,
      ),
    )
    expect(screen.getByText('\u202a@labels.example\u202c')).toBeTruthy()
    expect(screen.getByText('By \u202a@labels.example\u202c')).toBeTruthy()
    expect(screen.queryByText('Liked by 0 users')).toBeNull()
    expect(last('avatar')).toHaveProperty('avatar', undefined)
    expect(screen.getByText('Required in your region')).toBeTruthy()
    expect(last('flag')).toMatchObject({fill: '#567', size: 'sm'})
  })
  it('nested plural selects local German provider rather than global English', () => {
    const {LikeCount} = Card
    const local = setupI18n({locale: 'de', messages: {de}})
    render(
      wrapped(
        <>
          <LikeCount likeCount={1} />
          <LikeCount likeCount={2} />
        </>,
        local,
      ),
    )
    expect(screen.getByText('Gefällt 1 Nutzer')).toBeTruthy()
    expect(screen.getByText('Gefällt 2 Nutzern')).toBeTruthy()
  })
  it('loader preserves default/custom loading, error precedence/message and raw SDK data identity', () => {
    const {Loader} = Card
    const component = jest.fn(
      ({
        labeler: data,
      }: {
        labeler: app.bsky.labeler.defs.LabelerViewDetailed
      }) => <Text>{data.creator.handle}</Text>,
    )
    const ErrorView = ({error}: {error: string}) => <Text>{error}</Text>
    const Loading = () => <Text>Custom loading</Text>
    mockLoading = true
    mockData = labeler
    mockError = new Error('offline')
    const a = render(
      wrapped(
        <Loader
          did={labeler.creator.did}
          component={component}
          error={ErrorView}
        />,
      ),
    )
    expect(screen.getByText('Loading')).toBeTruthy()
    expect(component).not.toHaveBeenCalled()
    expect(mockQuery).toHaveBeenLastCalledWith({did: labeler.creator.did})
    a.unmount()
    const b = render(
      wrapped(
        <Loader
          did={labeler.creator.did}
          component={component}
          loading={Loading}
        />,
      ),
    )
    expect(screen.getByText('Custom loading')).toBeTruthy()
    b.unmount()
    mockLoading = false
    const c = render(
      wrapped(
        <Loader
          did={labeler.creator.did}
          component={component}
          error={ErrorView}
        />,
      ),
    )
    expect(screen.getByText('offline')).toBeTruthy()
    expect(component).not.toHaveBeenCalled()
    c.unmount()
    mockError = new Error('')
    mockData = undefined
    const d = render(
      wrapped(
        <Loader
          did={labeler.creator.did}
          component={component}
          error={ErrorView}
        />,
      ),
    )
    expect(screen.getByText('Unknown error')).toBeTruthy()
    d.unmount()
    mockError = null
    mockData = labeler
    render(wrapped(<Loader did={labeler.creator.did} component={component} />))
    expect(screen.getByText(labeler.creator.handle)).toBeTruthy()
    expect(component.mock.calls.at(-1)?.[0].labeler).toBe(labeler)
  })
  it('verification loader and exact rich link metric use the active independent locale', () => {
    const local = setupI18n({locale: 'de', messages: {de}})
    render(wrapped(<Screen />, local))
    expect(
      screen.getByTestId('ModerationVerificationSettingsScreen'),
    ).toBeTruthy()
    expect(last('loader').size).toBe('xl')
    expect(mockGutters).toHaveBeenCalledWith(['base'])
    expect(last('inline').overridePresentation).toBe(true)
    expect(last('inline').to).toBe(
      'https://bsky.social/about/blog/04-21-2025-verification',
    )
    expect(last('inline').children).toBe(
      'Hier erfährst du mehr (auf Englisch).',
    )
    act(() => (last('inline').onPress as () => void)())
    expect(mockMetric).toHaveBeenCalledWith('verification:learn-more', {
      location: 'verificationSettings',
    })
    expect(mockMetric.mock.contexts[0]).toBe(mockAnalytics)
  })
  it('verification setting forwards value and pending disabled and exact mutation without network', () => {
    mockPreferences = {verificationPrefs: {hideBadges: true}}
    mockPending = true
    render(wrapped(<Screen />))
    expect(screen.queryByTestId('loader')).toBeNull()
    const toggle = last('toggle')
    expect(toggle).toMatchObject({
      type: 'checkbox',
      name: 'hideBadges',
      label: 'Hide verification badges',
      value: true,
      disabled: true,
    })
    act(() => (toggle.onChange as (value: boolean) => void)(false))
    expect(mockMutate).toHaveBeenCalledWith({hideBadges: false})
    expect(screen.getByTestId('platform')).toBeTruthy()
  })
})
