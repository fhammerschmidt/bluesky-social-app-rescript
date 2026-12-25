import {createElement as mockCreateElement, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {PostFeedReason} from './PostFeedReason'

type Props = Parameters<typeof PostFeedReason>[0]
const did = 'did:plc:aaaaaaaaaaaaaaaaaaaaaaaa',
  other = 'did:plc:bbbbbbbbbbbbbbbbbbbbbbbb'
const profile = {did, handle: 'alice.test', displayName: '  Alice ✓  '}
const mockTheme = {atoms: {text_contrast_medium: {color: 'medium'}}}
let mockAccount: unknown
const mockEvents: unknown[][] = []
const mockModeration = {
  ui(this: unknown, context: string) {
    mockEvents.push(['ui', context, this === mockModeration])
    return {filter: false, blur: false, alert: false, inform: false}
  },
}
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockHover = jest.fn((_props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_type: string, _props: Record<string, unknown>) => {})
const mockFeedName = jest.fn((_props: Record<string, unknown>) => {})
const mockOpenReposter = jest.fn(() => mockEvents.push(['open-reposter']))

jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/components/Link', () => ({
  Link: (props: Record<string, unknown> & {children?: ReactNode}) => {
    mockLink(props)
    return mockCreateElement(MockView, {testID: 'link'}, props.children)
  },
}))
jest.mock('#/components/ProfileHoverCard', () => ({
  ProfileHoverCard: (
    props: Record<string, unknown> & {children?: ReactNode},
  ) => {
    mockHover(props)
    return mockCreateElement(
      MockView,
      {testID: 'hover-profile'},
      props.children,
    )
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({
    style,
    children,
    numberOfLines,
  }: {
    style: object
    children: ReactNode
    numberOfLines: number
  }) => mockCreateElement(MockText, {style, numberOfLines}, children),
}))
jest.mock('#/components/icons/SvgIconRepost', () => ({
  Repost_Stroke2_Corner3_Rounded: (props: Record<string, unknown>) => {
    mockIcon('repost', props)
    return mockCreateElement(MockView, {testID: 'repost-icon'})
  },
}))
jest.mock('#/components/icons/SvgIconPin', () => ({
  Pin_Stroke2_Corner0_Rounded: (props: Record<string, unknown>) => {
    mockIcon('pin', props)
    return mockCreateElement(MockView, {testID: 'pin-icon'})
  },
}))
jest.mock('#/view/com/util/FeedInfoText', () => {
  const FeedNameText = (props: Record<string, unknown>) => {
    mockFeedName(props)
    return mockCreateElement(MockText, {testID: 'feed-name'}, 'Feed Name')
  }
  return {FeedNameText, make: FeedNameText}
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocalProvider({children}: {children: ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
const reset = () => {
  mockEvents.length = 0
  mockLink.mockClear()
  mockHover.mockClear()
  mockIcon.mockClear()
  mockFeedName.mockClear()
  mockOpenReposter.mockClear()
}
const source = {
  $type: 'reasonFeedSource',
  uri: 'at://did:plc:owner/app.bsky.feed.generator/feed',
  href: '/profile/feed.test/feed/example',
}
const repost = {
  $type: 'app.bsky.feed.defs#reasonRepost',
  by: profile,
  indexedAt: '2026-01-01T04:05:06Z',
}
const pin = {$type: 'app.bsky.feed.defs#reasonPin'}
test.each([
  source,
  Object.assign(Object.create({$type: 'reasonFeedSource'}), {
    uri: source.uri,
    href: source.href,
  }),
])(
  'renders feed source with actual inherited discriminator and rich component',
  reason => {
    reset()
    mockAccount = undefined
    const screen = render(mockCreateElement(PostFeedReason, {reason}), {
      wrapper: wrapper(),
    })
    expect(screen.getByTestId('feed-name')).toBeTruthy()
    expect(mockLink.mock.calls[0][0]).toMatchObject({
      label: 'Go to feed',
      to: source.href,
    })
    expect(mockFeedName.mock.calls[0][0]).toMatchObject({
      uri: source.uri,
      href: source.href,
      numberOfLines: 1,
    })
    expect(mockHover).not.toHaveBeenCalled()
    screen.unmount()
  },
)

test.each([
  {account: {did}, label: 'Reposted by you'},
  {account: {did: other}, label: 'Reposted by Alice'},
  {account: undefined, label: 'Reposted by Alice'},
  {account: null, label: 'Reposted by Alice'},
])(
  'preserves actual owner classification and moderation receiver ($label)',
  ({account, label}) => {
    reset()
    mockAccount = account
    const screen = render(
      mockCreateElement(PostFeedReason, {
        reason: repost,
        moderation: mockModeration as unknown as Props['moderation'],
        onOpenReposter: mockOpenReposter,
      }),
      {wrapper: wrapper()},
    )
    expect(screen.getByText(label)).toBeTruthy()
    const props = mockLink.mock.calls[0][0]
    expect(props.label).toBe(label)
    expect(props.onPress).toBe(mockOpenReposter)
    mockOpenReposter()
    expect(mockOpenReposter).toHaveBeenCalledTimes(1)
    expect(mockHover.mock.calls[0][0].did).toBe(did)
    expect(mockIcon.mock.calls[0]).toMatchObject([
      'repost',
      {width: 13, height: 13},
    ])
    expect(mockEvents.filter(event => event[0] === 'ui')).toEqual([
      ['ui', 'displayName', true],
    ])
    screen.unmount()
  },
)

test('pin renders its icon without a link; unknown reason remains absent', () => {
  reset()
  mockAccount = null
  const screen = render(mockCreateElement(PostFeedReason, {reason: pin}), {
    wrapper: wrapper(),
  })
  expect(screen.getByText('Pinned')).toBeTruthy()
  expect(mockIcon.mock.calls[0]).toMatchObject(['pin', {width: 13, height: 13}])
  expect(mockLink).not.toHaveBeenCalled()
  screen.rerender(
    mockCreateElement(PostFeedReason, {reason: {$type: 'unknown'}}),
  )
  expect(screen.toJSON()).toBeNull()
  screen.unmount()
})
