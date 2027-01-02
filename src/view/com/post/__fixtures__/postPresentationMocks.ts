import {createElement, Fragment} from 'react'
import {type StyleProp, type View, type ViewStyle} from 'react-native'
import {render} from '@testing-library/react-native'

const mockCaptures: Record<string, Array<Record<string, unknown>>> = {}
let mockTrace: unknown[][] = []
const mockLeaf = (name: string, children = false) =>
  function MockLeaf(props: Record<string, unknown>) {
    ;(mockCaptures[name] ??= []).push(props)
    return children
      ? createElement(
          Fragment,
          null,
          ...((Array.isArray(props.children)
            ? props.children
            : [props.children]) as React.ReactNode[]),
        )
      : null
  }
const mockNamed = (name: string, children = false) => {
  const Component = mockLeaf(name, children)
  return {[name]: Component, make: Component}
}
const mockTombstone = Symbol('deleted')
let mockShadow: unknown = undefined
let mockEdited: unknown = undefined
const mockRawReturn = {raw: true}
const mockQueryClient = {query: true}
const mockSource = {source: true}
const mockAccount = {did: 'did:plc:abcdefghijklmnopqrstuvwx'}
const mockAnalytics = {
  metric(event: unknown, value: unknown) {
    mockTrace.push(['metric', this === mockAnalytics, event, value])
    return mockRawReturn
  },
}
const mockSend = function (this: unknown, value: unknown) {
  mockTrace.push(['send', this === mockFeedback, value])
  return mockRawReturn
}
const mockOpen = function (this: unknown, value: unknown) {
  mockTrace.push(['open', this === mockComposer, value])
  return mockRawReturn
}
const mockComposer = {openComposer: mockOpen}
const mockFeedback = {
  sendInteraction: mockSend,
  feedSourceInfo: mockSource,
  feedDescriptor: 'feed:descriptor',
}
const mockPalette = {colors: {border: '#123456'}}
const mockTheme = {
  name: 'light',
  atoms: {border_contrast_low: {borderColor: '#333'}},
  palette: {contrast_100: '#111', contrast_200: '#222'},
}
const mockHint = {type: 'moderation'}
const mockModeration = {
  ui(kind: string) {
    mockTrace.push(['ui', kind, this === mockModeration])
    return mockHint
  },
}
const mockHidden = new Set<string>()
const mockLive = {isActive: true}
let mockStash: unknown
const mockOnShowLess = jest.fn()
const mockAtom = {
  pb_xs: {paddingBottom: 2},
  mb_2xs: {marginBottom: 2},
  flex_1: {flex: 1},
  text_md: {fontSize: 16},
  flex_row: {flexDirection: 'row'},
  align_center: {alignItems: 'center'},
  gap_xs: {gap: 2},
  pt_sm: {paddingTop: 4},
  flex_shrink: {flexShrink: 1},
  py_sm: {paddingVertical: 4},
  overflow_hidden: {overflow: 'hidden'},
  border_t: {borderTopWidth: 1},
}
jest.doMock('#/alf', () => ({
  get atoms() {
    return mockAtom
  },
  useTheme: () => mockTheme,
  select: (name: string, options: Record<string, string>) => options[name],
}))
jest.doMock('#/analytics', () => ({
  useAnalytics: () => mockAnalytics,
  Features: {PostFeedKnownLikersEnable: 'known'},
}))
jest.doMock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.doMock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.doMock('#/lib/hooks/usePalette', () => ({usePalette: () => mockPalette}))
jest.doMock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => mockComposer,
}))
jest.doMock('#/state/queries/unstableProfileCache', () => {
  const original = jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  )
  return {
    ...jest.requireActual<
      typeof import('#/state/queries/unstableProfileCache')
    >('#/state/queries/unstableProfileCache'),
    unstableCacheProfileView: original.unstableCacheProfileView,
  }
})
jest.doMock('#/state/queries/profile', () => ({
  unstableCacheProfileView: (client: unknown, profile: unknown) =>
    mockTrace.push(['cache', client === mockQueryClient, profile]),
}))
jest.doMock('#/state/cache/postShadow', () => ({
  get POST_TOMBSTONE() {
    return mockTombstone
  },
  usePostShadow: (post: unknown) => mockShadow ?? post,
  getShadowedPostRecord: (_post: unknown, record: unknown) =>
    mockEdited ?? record,
}))
jest.doMock('#/features/feedFeedback/FeedFeedback', () => ({
  useFeedFeedbackContext: () => mockFeedback,
  repostVia: (reason: unknown) =>
    reason && typeof reason === 'object' && 'uri' in reason && 'cid' in reason
      ? {uri: reason.uri, cid: reason.cid}
      : undefined,
  FeedItemProvider: mockLeaf('FeedItemProvider', true),
}))
jest.doMock('#/features/feedFeedback/postSource', () => ({
  stashPostSource: (source: unknown) => {
    mockStash = source
    mockTrace.push(['stash', source])
  },
}))
jest.doMock('#/features/liveNow/liveNowState', () =>
  jest.requireMock<typeof import('#/features/liveNow')>('#/features/liveNow'),
)
jest.doMock('#/features/liveNow', () => ({useActorStatus: () => mockLive}))
jest.doMock('#/state/threadgateHiddenReplies', () => ({
  useMergedThreadgateHiddenReplies: (props: unknown) => {
    mockTrace.push(['threadgate', props])
    return mockHidden
  },
}))
jest.doMock('#/lib/routes/links', () => ({
  makeProfileLink: (author: {handle: string}, ...parts: string[]) =>
    `/profile/${author.handle}/${parts.join('/')}`,
}))
jest.doMock('#/components/images/Gallery/ImageGallery', () => ({
  GalleryBleed: jest.requireActual<{
    Bleed: React.ComponentType<{children: React.ReactNode}>
  }>('#/components/Gallery/Bleed').Bleed,
}))
jest.doMock(
  '#/components/images/Gallery/maybeApplyGalleryOffsetStyles',
  () => ({
    maybeApplyGalleryOffsetStyles: (kind: string, props: unknown) => {
      mockTrace.push(['offset', kind, props])
      return null
    },
  }),
)
jest.doMock(
  '#/components/moderation/ReportDialog/ReportDialogMetadataContext',
  () => ({Provider: mockLeaf('Provider', true)}),
)
const mockNode = {measureLayout: jest.fn()}
let mockMeasured: unknown
jest.doMock('#/view/com/util/LegacyLink', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  const {useGalleryBleed} = jest.requireActual<{
    useGalleryBleed: () => {bleedRef: React.RefObject<unknown>}
  }>('#/components/Gallery/Bleed')
  const Probe = () => {
    'use no memo'
    const {bleedRef} = useGalleryBleed()
    React.useLayoutEffect(() => {
      mockMeasured = bleedRef
    })
    return null
  }
  const Link = (props: Record<string, unknown>) => {
    'use no memo'
    ;(mockCaptures.Link ??= []).push(props)
    return React.createElement(
      RN.View,
      {
        testID: 'bleedHost',
        ref: props.ref as React.ComponentProps<typeof View>['ref'],
        style: props.style as StyleProp<ViewStyle>,
      },
      ...(Array.isArray(props.children) ? props.children : [props.children]),
      React.createElement(Probe, {key: 'probe'}),
    )
  }
  return {Link, make: Link}
})
const renderWithHost = (element: React.ReactElement) =>
  render(element, {
    createNodeMock: element =>
      (element.props as Record<string, unknown>).testID === 'bleedHost'
        ? mockNode
        : {},
  })
jest.doMock('#/view/com/util/PostMeta', () => mockNamed('PostMeta'))
jest.doMock('#/view/com/util/UserAvatar', () =>
  mockNamed('PreviewableUserAvatar'),
)
jest.doMock('#/components/moderation/ContentHider', () =>
  mockNamed('ContentHider', true),
)
jest.doMock('#/components/moderation/PostAlerts', () => mockNamed('PostAlerts'))
jest.doMock('#/components/Post/Embed/PostEmbed', () => ({
  ...mockNamed('Embed'),
  PostEmbedViewContext: {Feed: 'Feed'},
}))
jest.doMock('#/components/Post/KnownLikers', () => mockNamed('KnownLikers'))
jest.doMock('#/components/Post/PostRepliedTo', () => mockNamed('PostRepliedTo'))
jest.doMock('#/components/Post/ShowMoreTextButton', () =>
  mockNamed('ShowMoreTextButton'),
)
jest.doMock('#/components/Post/Translated', () => mockNamed('TranslatedPost'))
jest.doMock('#/components/PostControls/PostControls', () =>
  mockNamed('PostControls'),
)
jest.doMock('#/components/PostControls/DiscoverDebug', () =>
  mockNamed('DiscoverDebug'),
)
jest.doMock('#/components/RichText', () => mockNamed('RichText'))
jest.doMock('#/components/SubtleHover', () => mockNamed('SubtleHover'))
jest.doMock('#/view/com/posts/PostFeedReason', () =>
  mockNamed('PostFeedReason'),
)
jest.doMock('#/screens/PostThread/components/ThreadItemPostNumber', () => ({
  ...mockNamed('ThreadItemPostNumber'),
  POST_NUMBER_INLINE_OFFSET: 5,
  useHasThreadItemPostNumber: (numbering: unknown) => Boolean(numbering),
}))

let mockModerationOpts: unknown = {opts: true}
jest.doMock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOpts,
}))
jest.doMock('@bsky/sdk/moderation', () => ({
  ...jest.requireActual<typeof import('@bsky/sdk/moderation')>(
    '@bsky/sdk/moderation',
  ),
  moderatePost: (post: unknown, opts: unknown) => {
    mockTrace.push(['moderate', post, opts])
    return mockModeration
  },
}))
const clear = () => {
  for (const key of Object.keys(mockCaptures)) delete mockCaptures[key]
  mockTrace = []
  mockStash = undefined
  mockHidden.clear()
  mockShadow = undefined
  mockEdited = undefined
  mockModerationOpts = {opts: true}
}
const last = (name: string) => mockCaptures[name]?.at(-1)
const call = (name: string, prop: string) =>
  (last(name)?.[prop] as () => unknown)()

const resetTrace = () => {
  mockTrace = []
}
const setPostShadow = (shadow: unknown, edited?: unknown) => {
  mockShadow = shadow
  mockEdited = edited
}
const setModerationOpts = (opts: unknown) => {
  mockModerationOpts = opts
}
const outerBeforePress = () => {
  mockTrace.push(['outer-before'])
  return mockRawReturn
}
export {
  call,
  clear,
  last,
  mockAccount,
  mockCaptures,
  mockHidden,
  mockMeasured,
  mockModeration,
  mockNode,
  mockOnShowLess,
  mockStash,
  mockTombstone,
  mockTrace,
  outerBeforePress,
  renderWithHost,
  resetTrace,
  setModerationOpts,
  setPostShadow,
}
