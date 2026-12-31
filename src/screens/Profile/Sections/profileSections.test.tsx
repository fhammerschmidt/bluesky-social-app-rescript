import {createRef, forwardRef, type PropsWithChildren} from 'react'
import {
  type GestureResponderEvent,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type PostFeedRef} from '#/view/com/posts/LegacyPostFeed'
import {type EmptyStateButtonProps} from '#/view/com/util/EmptyState'
import {ProfileFeedSection} from './Feed'
import {LabelerListHeader, ProfileLabelsSection} from './Labels'
import {type SectionRef} from './types'

type P = Record<string, unknown>
let mockNative = true
let mockIOS = true
let mockCanGoBack = true
const mockTrace: unknown[][] = []
const mockQueryClient = {}
const mockQueryKey = ['feed']
const mockNavigationState = {index: 1}
const mockHomeAction = {type: 'NAVIGATE', payload: {name: 'Home'}}
const mockScrollToOffset = jest.fn((p: unknown) => {
  mockTrace.push(['scroll', p])
})
const mockTruncate = jest.fn((_qc: unknown, key: unknown) => {
  mockTrace.push(['truncate', key])
  return Promise.resolve()
})
const mockFindTag = jest.fn((_list: unknown) => 73)
const mockRenderCount = jest.fn((_p: unknown) => 11)
const mockPostFeed = jest.fn((_p: P) => {})
const mockLoadLatest = jest.fn((_p: P) => {})
const mockEmptyState = jest.fn((_p: P) => {})
const mockLabelList = jest.fn((_p: P) => {})
const mockPreference = jest.fn((_p: P) => {})
const mockFooter = jest.fn((_p: P) => {})
const mockButton = jest.fn((_p: P) => {})
const mockLookup = jest.fn((name: string, defs: {identifier: string}[]) =>
  defs.find(x => x.identifier === name),
)
const mockSubscribe = jest.fn(
  (_labeler: unknown, opts: {subscribed: boolean}) => opts.subscribed,
)
const mockInterpret = jest.fn(
  (labeler: {definitions: unknown[]}) => labeler.definitions,
)
const mockNavigation = {
  canGoBack: () => mockCanGoBack,
  goBack: () => mockTrace.push(['goBack']),
  getState: () => mockNavigationState,
  dispatch: (action: unknown) => mockTrace.push(['dispatch', action]),
}
const mockGetHome = jest.fn((_state: unknown, _kind: unknown) => mockHomeAction)
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getHomeNavigationAction: (s: unknown, k: unknown) => mockGetHome(s, k),
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/state/queries/LegacyPostFeedQuery', () => ({
  RQKEY: () => mockQueryKey,
}))
jest.mock('#/state/queries/StructuredQueryKey', () => {
  const original = jest.requireMock<typeof import('#/state/queries/util')>(
    '#/state/queries/util',
  )
  return {
    ...jest.requireActual<typeof import('#/state/queries/StructuredQueryKey')>(
      '#/state/queries/StructuredQueryKey',
    ),
    truncateAndInvalidate: original.truncateAndInvalidate,
  }
})
jest.mock('#/state/queries/util', () => ({
  truncateAndInvalidate: (q: unknown, k: unknown) => mockTruncate(q, k),
}))
jest.mock('#/view/com/util/listNativeTag', () => ({
  findListNativeTag: (v: unknown) => mockFindTag(v),
}))
jest.mock('#/lib/hooks/useInitialNumToRender', () => ({
  useInitialNumToRender: (v: unknown) => mockRenderCount(v),
}))
jest.mock('#/view/com/posts/LegacyPostFeed', () => ({
  PostFeed: (p: P) => {
    'use no memo'
    mockPostFeed(p)
    return <MockText>post feed</MockText>
  },
}))
jest.mock('#/view/com/util/load-latest/LoadLatestBtn', () => {
  const Component = (p: P) => {
    'use no memo'
    mockLoadLatest(p)
    return <MockText>latest posts</MockText>
  }
  return {LoadLatestBtn: Component, make: Component}
})
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = (p: P) => {
    'use no memo'
    mockEmptyState(p)
    return <MockText>{String(p.message)}</MockText>
  }
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/List', () => ({
  List: (p: P) => {
    'use no memo'
    mockLabelList(p)
    return (
      <MockView>
        {p.ListHeaderComponent as React.ReactNode}
        {p.ListFooterComponent as React.ReactNode}
      </MockView>
    )
  },
}))
jest.mock('#/components/Lists', () => {
  const C = (p: P) => {
    'use no memo'
    mockFooter(p)
    return null
  }
  return {ListFooter: C, Footer$make: C}
})
jest.mock('#/components/moderation/LabelPreference', () => ({
  LabelerLabelPreference: (p: P) => {
    'use no memo'
    mockPreference(p)
    return <MockText>preference</MockText>
  },
}))
jest.mock('#/components/Divider', () => ({
  Divider: () => <MockText>divider</MockText>,
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>loading</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockButton(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconEditBig', () => ({
  EditBig_Stroke1_Corner0_Rounded: () => null,
}))
jest.mock('@bsky/sdk/moderation', () => ({
  interpretLabelValueDefinitions: (v: {definitions: unknown[]}) =>
    mockInterpret(v),
}))
jest.mock('#/lib/moderation', () => ({
  isLabelerSubscribed: (a: unknown, b: {subscribed: boolean}) =>
    mockSubscribe(a, b) ? {did: 'did:plc:labeler'} : undefined,
  lookupLabelValueDefinition: (a: string, b: {identifier: string}[]) =>
    mockLookup(a, b),
}))
jest.mock('#/alf', () => {
  const atoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
  const theme = {
    atoms: {
      text_contrast_low: {color: 'low'},
      text_contrast_medium: {color: 'medium'},
      text_contrast_high: {color: 'high'},
      bg_contrast_25: {backgroundColor: 'bg'},
      border_contrast_low: {borderColor: 'low'},
    },
  }
  return {
    atoms,
    tokens: {borderRadius: {md: 12}},
    ios: (v: unknown) => (mockIOS ? v : undefined),
    useTheme: () => theme,
  }
})

const latest = (f: jest.Mock<void, [P]>) => f.mock.calls.at(-1)![0]
const wrap = (children: React.ReactElement) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const scrollElRef = {current: {scrollToOffset: mockScrollToOffset}}
const makeLabeler = (blocking?: string) => ({
  creator: {did: 'did:plc:labeler', handle: 'labeler.test', viewer: {blocking}},
  policies: {labelValues: ['a', 'b', 'a', 'missing', 'c']},
  definitions: [
    {identifier: 'a', configurable: true},
    {identifier: 'b', configurable: false},
    {identifier: 'c', configurable: true},
  ],
})
function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockNative = true
  mockIOS = true
  mockCanGoBack = true
  i18n.loadAndActivate({locale: 'en', messages: en})
}

describe.each([
  ['port', ProfileFeedSection, ProfileLabelsSection, LabelerListHeader],
] as const)('profile sections %s', (_name, Feed, Labels, Header) => {
  beforeEach(reset)
  test('feed: scroll/ref, adjusted rendering and video platform gates', async () => {
    const ref = createRef<SectionRef>(),
      setTag = jest.fn(),
      postFeedRef = createRef<PostFeedRef>()
    const p = {
      ref,
      feed: 'author|did:plc:labeler|posts_and_author_threads',
      headerHeight: 50,
      isFocused: true,
      scrollElRef,
      setScrollViewTag: setTag,
      postFeedRef,
    } as unknown as React.ComponentProps<typeof Feed>
    const tree = await renderAsync(wrap(<Feed {...p} />))
    const f = latest(mockPostFeed)
    expect(f).toMatchObject({
      feed: p.feed,
      enabled: true,
      headerOffset: 50,
      progressViewOffset: 0,
      initialNumToRender: 11,
      isVideoFeed: false,
    })
    expect(f.ref === postFeedRef).toBe(true)
    expect(f.scrollElRef === scrollElRef).toBe(true)
    expect(mockRenderCount).toHaveBeenCalledWith({screenHeightOffset: 50})
    expect(mockFindTag).toHaveBeenCalledWith(scrollElRef.current)
    expect(setTag).toHaveBeenCalledWith(73)
    expect(mockLoadLatest).not.toHaveBeenCalled()
    await act(async () => {
      ;(f.onHasNew as (v: boolean) => void)(true)
      await Promise.resolve()
    })
    expect(latest(mockLoadLatest).showIndicator).toBe(true)
    await act(async () => {
      ref.current?.scrollToTop()
      await Promise.resolve()
    })
    expect(mockTrace).toEqual([
      ['scroll', {animated: true, offset: -50}],
      ['truncate', mockQueryKey],
    ])
    expect(mockTruncate).toHaveBeenCalledWith(mockQueryClient, mockQueryKey)
    const empty = await renderAsync(
      wrap((f.renderEmptyState as () => React.ReactElement)()),
    )
    expect(latest(mockEmptyState)).toMatchObject({
      message: 'No posts yet',
      iconSize: '3xl',
      style: {width: '100%'},
    })
    await empty.unmountAsync()
    await tree.unmountAsync()
    mockNative = false
    mockIOS = false
    const video = {
      ...p,
      feed: 'author|did:plc:labeler|posts_with_video',
    } as typeof p
    const web = await renderAsync(wrap(<Feed {...video} />))
    expect(latest(mockPostFeed)).toMatchObject({
      isVideoFeed: false,
      initialNumToRender: undefined,
      progressViewOffset: undefined,
    })
    mockNative = true
    // A fresh mount is needed because the original compiler treats env imports as static.
    await web.unmountAsync()
    const native = await renderAsync(wrap(<Feed {...video} />))
    expect(latest(mockPostFeed)).toMatchObject({
      isVideoFeed: true,
      renderEndOfFeed: undefined,
    })
    await native.unmountAsync()
  })
  test('feed: typed empty-state props and both React ref forms preserve original JS identity', async () => {
    const callback = jest.fn((_handle: PostFeedRef | null) => () => {})
    const objectRef = createRef<PostFeedRef>()
    const press = jest.fn((_event: GestureResponderEvent) => {})
    const FunctionIcon = () => <MockText>function icon</MockText>
    const ForwardIcon = forwardRef<unknown, {size?: string}>((_props, _ref) => (
      <MockText>forward ref icon</MockText>
    ))
    ForwardIcon.displayName = 'ForwardIcon'
    const elementIcon = <MockText>element icon</MockText>
    const marker = Symbol('button metadata')
    const button = {
      label: 'Write',
      text: 'Write',
      icon: FunctionIcon,
      onPress: press,
      size: 'large',
      color: 'negative_subtle',
      variant: 'outline',
      shape: 'square',
      hitSlop: 8,
      style: {padding: 4},
      hoverStyle: {opacity: 0.8},
      accessibilityRole: 'button',
      accessibilityState: {selected: true, disabled: false},
      [marker]: 'untouched',
    } as const
    const checkedButton: EmptyStateButtonProps = button
    const icons = [FunctionIcon, elementIcon, ForwardIcon] as const
    for (const [index, emptyStateIcon] of icons.entries()) {
      const postFeedRef = index === 1 ? objectRef : callback
      const rendered = await renderAsync(
        wrap(
          <Feed
            feed="author|did:plc:labeler|posts_and_author_threads"
            headerHeight={50}
            isFocused
            scrollElRef={
              scrollElRef as unknown as React.ComponentProps<
                typeof Feed
              >['scrollElRef']
            }
            setScrollViewTag={jest.fn()}
            emptyStateButton={checkedButton}
            emptyStateIcon={emptyStateIcon}
            postFeedRef={postFeedRef}
          />,
        ),
      )
      const f = latest(mockPostFeed)
      expect(f.ref === postFeedRef).toBe(true)
      const empty = await renderAsync(
        wrap((f.renderEmptyState as () => React.ReactElement)()),
      )
      expect(latest(mockEmptyState).icon === emptyStateIcon).toBe(true)
      expect(latest(mockEmptyState).button === button).toBe(true)
      expect(callback).not.toHaveBeenCalled()
      expect(press).not.toHaveBeenCalled()
      await empty.unmountAsync()
      await rendered.unmountAsync()
    }
  })
  test('labels: dedupe configurable definitions, preserve raw objects, scroll and ref', async () => {
    const ref = createRef<SectionRef>(),
      setTag = jest.fn(),
      labeler = makeLabeler(),
      opts = {subscribed: true}
    const p = {
      ref,
      isLabelerLoading: false,
      labelerInfo: labeler,
      labelerError: null,
      moderationOpts: opts,
      scrollElRef,
      headerHeight: 50,
      isFocused: true,
      setScrollViewTag: setTag,
    } as unknown as React.ComponentProps<typeof Labels>
    const tree = await renderAsync(wrap(<Labels {...p} />))
    const f = latest(mockLabelList)
    expect(f.data).toEqual([labeler.definitions[0], labeler.definitions[2]])
    expect((f.data as unknown[])[0] === labeler.definitions[0]).toBe(true)
    expect(mockLookup.mock.calls.map(x => x[0])).toEqual([
      'a',
      'b',
      'missing',
      'c',
    ])
    expect(mockSubscribe).toHaveBeenCalledWith(labeler, opts)
    expect(setTag).toHaveBeenCalledWith(73)
    expect(latest(mockFooter)).toMatchObject({height: 230})
    const render = f.renderItem as (p: P) => React.ReactElement
    const first = await renderAsync(
      render({item: labeler.definitions[0], index: 0}),
    )
    expect(latest(mockPreference)).toMatchObject({
      disabled: undefined,
      labelerDid: 'did:plc:labeler',
    })
    expect(
      latest(mockPreference).labelDefinition === labeler.definitions[0],
    ).toBe(true)
    expect(first.queryByText('divider')).toBeNull()
    await first.unmountAsync()
    const last = await renderAsync(
      render({item: labeler.definitions[2], index: 1}),
    )
    expect(last.getByText('divider')).toBeTruthy()
    await last.unmountAsync()
    ref.current?.scrollToTop()
    expect(mockTrace).toEqual([['scroll', {animated: true, offset: -50}]])
    await tree.rerenderAsync(wrap(<Labels {...p} isLabelerLoading />))
    expect(latest(mockLabelList).data).toEqual([])
    expect(tree.getByText('loading')).toBeTruthy()
    await tree.unmountAsync()
  })
  test('header: errors, go-back/home fallback, blocking, not subscribed, German catalog', async () => {
    const labeler = makeLabeler(
      'at://block',
    ) as unknown as React.ComponentProps<typeof Header>['labelerInfo']
    const p = {
      isLabelerLoading: false,
      labelerInfo: labeler,
      labelerError: null,
      hasValues: true,
      isSubscribed: false,
    }
    const tree = await renderAsync(wrap(<Header {...p} />))
    expect(
      tree.getByText(
        'Blocking does not prevent this labeler from placing labels on your account.',
      ),
    ).toBeTruthy()
    expect(
      tree.getByText('Subscribe to @labeler.test to use these labels:'),
    ).toBeTruthy()
    await tree.rerenderAsync(wrap(<Header {...p} hasValues={false} />))
    expect(
      tree.getByText(
        "This labeler hasn't declared what labels it publishes, and may not be active.",
      ),
    ).toBeTruthy()
    const error = new Error('bad labeler')
    await tree.rerenderAsync(wrap(<Header {...p} labelerError={error} />))
    expect(tree.getByText('Error: bad labeler')).toBeTruthy()
    expect(latest(mockButton)).toMatchObject({
      label: 'Go Back',
      accessibilityHint: 'Returns to previous page',
    })
    const goBack = latest(mockButton).onPress as () => void
    goBack()
    mockCanGoBack = false
    goBack()
    expect(mockTrace).toEqual([['goBack'], ['dispatch', mockHomeAction]])
    expect(mockGetHome).toHaveBeenCalledWith(mockNavigationState, 'navigate')
    await act(async () => {
      i18n.loadAndActivate({locale: 'de', messages: de})
      await Promise.resolve()
    })
    await tree.rerenderAsync(wrap(<Header {...p} />))
    expect(
      tree.queryByText('Subscribe to @labeler.test to use these labels:'),
    ).toBeNull()
    expect(JSON.stringify(tree.toJSON())).toContain('labeler.test')
    await tree.unmountAsync()
  })
})
