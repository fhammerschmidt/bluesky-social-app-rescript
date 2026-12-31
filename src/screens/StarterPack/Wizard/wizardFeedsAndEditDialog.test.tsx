import {type PropsWithChildren, type ReactElement, type ReactNode} from 'react'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {DISCOVER_FEED_URI} from '#/lib/constants'
import {messages} from '#/locale/locales/en/messages'
import {
  type WizardAction,
  type WizardState,
} from '#/screens/StarterPack/Wizard/StarterPackWizardState'
import {type DialogControlProps} from '#/components/Dialog'
import {WizardEditListDialog} from '#/components/StarterPack/Wizard/WizardEditListDialog'
import {
  WizardFeedCard,
  WizardProfileCard,
} from '#/components/StarterPack/Wizard/WizardListCard'
import {type app} from '#/lexicons'
import {StepFeeds} from './StepFeeds'

const target = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'target.test',
} as app.bsky.actor.defs.ProfileViewDetailed
const first = {
  did: 'did:plc:zzzzzzzzzzzzzzzzzzzzzzzz',
  handle: 'first.test',
} as app.bsky.actor.defs.ProfileView
const feed = (
  name: string,
  uri = `at://${target.did}/app.bsky.feed.generator/${name}`,
) =>
  ({
    uri,
    did: target.did,
    cid: 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
    creator: first,
    displayName: name,
    indexedAt: '2026-01-02T03:04:05.000Z',
  }) as app.bsky.feed.defs.GeneratorView
const saved = feed('saved'),
  discover = feed('discover', DISCOVER_FEED_URI),
  popular = feed('popular'),
  found = feed('found')
const moderationOpts = {} as ModerationOpts
const mockDispatch = jest.fn((_action: WizardAction) => {})
let mockState: WizardState
let mockSavedResult: {data?: object; isFetchedAfterMount: boolean}
let mockPopularResult: {data?: object; isLoading: boolean}
let mockSearchResult: {
  data?: object
  hasNextPage: boolean
  isFetching: boolean
  isFetchingNextPage: boolean
}
let mockScreenReader = false
let mockWeb = true
const mockFetchPopular = jest.fn(() => Promise.resolve(undefined))
const mockFetchSearch = jest.fn(() => Promise.resolve(undefined))
const mockSearch = jest.fn((_args: object) => ({
  ...mockSearchResult,
  fetchNextPage: mockFetchSearch,
}))
const mockPopular = jest.fn((_args: object) => ({
  ...mockPopularResult,
  fetchNextPage: mockFetchPopular,
}))
type FeedListProps = {
  data?: object[]
  renderItem: (info: {item: object; index: number}) => ReactElement
  keyExtractor: (item: object) => string
  onEndReached?: () => void
  onEndReachedThreshold: number
  renderScrollComponent: (props: object) => ReactElement
  ListEmptyComponent: ReactNode
  ListFooterComponent?: ReactElement
  style: unknown
  keyboardDismissMode: string
  keyboardShouldPersistTaps: string
}
type EditListProps = {
  ref: unknown
  data: object[]
  keyExtractor: (item: object, index: number) => string
  renderItem: (info: {item: object; index: number}) => ReactElement
  ListHeaderComponent: ReactElement
  stickyHeaderIndices: number[]
  style: unknown
  webInnerStyle: unknown
  keyboardDismissMode: string
  removeClippedSubviews: boolean
  initialNumToRender: number
}
const mockList = jest.fn((_props: FeedListProps) => {})
const mockEditList = jest.fn((_props: EditListProps) => {})
const mockOuter = jest.fn((_props: object) => {})
jest.mock('#/screens/StarterPack/Wizard/StarterPackWizardState', () => ({
  useWizardState: () => [mockState, mockDispatch],
}))
jest.mock('#/state/queries/feedQueries', () => ({
  useSavedFeeds: () => mockSavedResult,
  useGetPopularFeedsQuery: (args: object) => mockPopular(args),
  usePopularFeedsSearch: (args: object) => mockSearch(args),
}))
jest.mock('#/state/a11y', () => ({
  useA11y: () => ({screenReaderEnabled: mockScreenReader}),
}))
jest.mock('#/lib/hooks/useInitialNumToRender', () => ({
  useInitialNumToRender: () => 17,
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[key]: true})}),
  useTheme: () => ({
    atoms: {
      border_contrast_medium: {borderColor: 'gray'},
      bg: {backgroundColor: 'white'},
    },
  }),
  native: (style: unknown) => (mockWeb ? undefined : style),
  web: (style: unknown) => (mockWeb ? style : undefined),
}))
jest.mock('#/components/StarterPack/Wizard/WizardListCard', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  const Profile = ({profile}: {profile: {handle: string}}) => {
    'use no memo'
    return <RN.Text>{profile.handle}</RN.Text>
  }
  const Feed = ({generator}: {generator: {displayName: string}}) => {
    'use no memo'
    return <RN.Text>{generator.displayName}</RN.Text>
  }
  return {
    WizardProfileCard: Profile,
    ProfileCard$make: Profile,
    WizardFeedCard: Feed,
    FeedCard$make: Feed,
  }
})
jest.mock('#/components/Lists', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  const Footer = () => {
    'use no memo'
    return <RN.Text>Footer</RN.Text>
  }
  return {ListFooter: Footer, Footer$make: Footer}
})
jest.mock('#/components/ScreenTransition', () => ({
  ScreenTransition: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/forms/SearchInput', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    SearchInput: ({
      value,
      onChangeText,
      onClearText,
    }: {
      value: string
      onChangeText: (v: string) => void
      onClearText: () => void
    }) => {
      'use no memo'
      return (
        <RN.View>
          <RN.TextInput
            testID="search"
            value={value}
            onChangeText={onChangeText}
          />
          <RN.Pressable testID="clear" onPress={onClearText}>
            <RN.Text>Clear</RN.Text>
          </RN.Pressable>
        </RN.View>
      )
    },
  }
})
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('react-native-keyboard-controller', () => ({
  KeyboardAwareScrollView: () => null,
}))
jest.mock('#/view/com/util/List', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    List: (props: FeedListProps) => {
      'use no memo'
      mockList(props)
      return (
        <View>
          {props.data?.length
            ? props.data.map((item, index) => (
                <View key={props.keyExtractor(item)}>
                  {props.renderItem({item, index})}
                </View>
              ))
            : props.ListEmptyComponent}
          {props.ListFooterComponent}
        </View>
      )
    },
  }
})
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: ({
      children,
      ...props
    }: PropsWithChildren<Record<string, unknown>>) => {
      'use no memo'
      mockOuter(props)
      return <RN.View>{children}</RN.View>
    },
    Handle: () => null,
    InnerFlatList: (props: EditListProps) => {
      'use no memo'
      mockEditList(props)
      return <RN.View>{props.ListHeaderComponent}</RN.View>
    },
  }
})
jest.mock('#/components/Button', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: ({
      label,
      onPress,
      children,
    }: PropsWithChildren<{label: string; onPress: () => void}>) => {
      'use no memo'
      return (
        <RN.Pressable
          accessibilityLabel={label}
          accessibilityHint=""
          onPress={onPress}>
          {children}
        </RN.Pressable>
      )
    },
    ButtonText: RN.Text,
  }
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
function wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.useFakeTimers()
  jest.clearAllMocks()
  mockState = {
    canNext: true,
    currentStep: 'Feeds',
    profiles: [target, first],
    profileLimit: 150,
    feeds: [saved],
    processing: false,
    transitionDirection: 'Forward',
    targetDid: target.did,
  }
  mockScreenReader = false
  mockWeb = true
  mockSavedResult = {
    data: {
      count: 4,
      feeds: [
        {type: 'feed', view: saved},
        {type: 'feed', view: discover},
        {type: 'list', view: {uri: 'list'}},
        {type: 'timeline'},
      ],
    },
    isFetchedAfterMount: false,
  }
  mockPopularResult = {
    data: {pages: [{feeds: [saved, popular]}]},
    isLoading: false,
  }
  mockSearchResult = {
    data: {pages: [{feeds: [found]}]},
    hasNextPage: true,
    isFetching: false,
    isFetchingNextPage: false,
  }
  i18n.loadAndActivate({locale: 'en', messages})
})
afterEach(() => jest.useRealTimers())
test('feed step keeps saved-first identity, removes Discover and duplicate sources, throttles search and respects paging gates', () => {
  const ui = render(<StepFeeds moderationOpts={moderationOpts} />, {wrapper})
  expect(mockPopular).toHaveBeenLastCalledWith({limit: 30})
  expect(mockSearch).toHaveBeenLastCalledWith({query: ''})
  expect(mockList.mock.lastCall?.[0].data).toEqual([saved, popular])
  expect(mockList.mock.lastCall?.[0].data?.[0]).toBe(saved)
  expect(mockList.mock.lastCall?.[0].data?.[1]).toBe(popular)
  expect(ui.queryByText('discover')).toBeNull()
  const list = mockList.mock.lastCall![0]
  expect(list).toMatchObject({
    style: {flex: 1},
    keyboardShouldPersistTaps: 'handled',
    keyboardDismissMode: 'on-drag',
    onEndReachedThreshold: 2,
  })
  expect(list.renderItem({item: saved, index: 0}).type).toBe(WizardFeedCard)
  const raw = {testID: 'scroll', unrecognized: 'keep'}
  const element = list.renderScrollComponent(raw)
  expect(element.props).toEqual(raw)
  expect(element.props).not.toBe(raw)
  act(() => list.onEndReached?.())
  expect(mockFetchPopular).toHaveBeenCalledTimes(1)
  fireEvent.changeText(ui.getByTestId('search'), 'found')
  expect(mockSearch).toHaveBeenLastCalledWith({query: ''})
  expect(mockList.mock.lastCall?.[0].data).toEqual([found])
  expect(mockList.mock.lastCall?.[0].ListFooterComponent?.props).toMatchObject({
    hasNextPage: true,
    isFetchingNextPage: false,
  })
  act(() => jest.advanceTimersByTime(499))
  expect(mockSearch).toHaveBeenLastCalledWith({query: ''})
  act(() => jest.advanceTimersByTime(1))
  expect(mockSearch).toHaveBeenLastCalledWith({query: 'found'})
  act(() => mockList.mock.lastCall?.[0].onEndReached?.())
  expect(mockFetchSearch).toHaveBeenCalledTimes(1)
  mockSearchResult = {...mockSearchResult, hasNextPage: false}
  ui.rerender(<StepFeeds moderationOpts={moderationOpts} />)
  act(() => mockList.mock.lastCall?.[0].onEndReached?.())
  expect(mockFetchSearch).toHaveBeenCalledTimes(1)
  mockScreenReader = true
  fireEvent.press(ui.getByTestId('clear'))
  expect(mockList.mock.lastCall?.[0].data).toEqual([saved, popular])
  expect(mockList.mock.lastCall?.[0].onEndReached).toBeUndefined()
  ui.unmount()
})
test('no saved result before mount remains empty; completed absent-result condition retains native original failure', () => {
  mockSavedResult = {isFetchedAfterMount: false}
  const ui = render(<StepFeeds moderationOpts={moderationOpts} />, {wrapper})
  expect(mockList.mock.lastCall?.[0].data).toBeUndefined()
  ui.unmount()
  mockSavedResult = {isFetchedAfterMount: true}
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  try {
    expect(() =>
      render(<StepFeeds moderationOpts={moderationOpts} />, {wrapper}),
    ).toThrow(TypeError)
  } finally {
    log.mockRestore()
  }
})
test('edit dialog keeps target-first raw profiles, feed array identity, shared ref and legacy Details raw row fallback', () => {
  const close = jest.fn()
  const control = {close} as unknown as DialogControlProps
  const props = {
    control,
    state: {
      ...mockState,
      currentStep: 'Profiles' as const,
      profiles: [target, first, target],
    },
    dispatch: mockDispatch,
    moderationOpts,
    profile: target,
  }
  const ui = render(<WizardEditListDialog {...props} />, {wrapper})
  expect(mockOuter.mock.lastCall?.[0]).toEqual({
    control,
    testID: 'newChatDialog',
    nativeOptions: {fullHeight: true},
  })
  const initial = mockEditList.mock.lastCall![0]
  expect(initial.data).toEqual([target, first])
  expect(initial.data[0]).toBe(target)
  expect(initial.keyExtractor(first, 1)).toBe(`${first.did}-1`)
  const profileRow = initial.renderItem({item: first, index: 1})
  expect(profileRow.type).toBe(WizardProfileCard)
  expect(profileRow.props).toMatchObject({
    btnType: 'remove',
    profile: first,
    dispatch: mockDispatch,
    state: props.state,
    moderationOpts,
  })
  expect(initial).toMatchObject({
    stickyHeaderIndices: [0],
    keyboardDismissMode: 'on-drag',
    removeClippedSubviews: true,
    initialNumToRender: 17,
  })
  expect(ui.getByText('Edit People')).toBeTruthy()
  fireEvent.press(ui.getByLabelText('Close'))
  expect(close).toHaveBeenCalledTimes(1)
  const feeds = [saved, popular]
  ui.rerender(
    <WizardEditListDialog
      {...props}
      state={{...props.state, currentStep: 'Feeds', feeds}}
    />,
  )
  const feedList = mockEditList.mock.lastCall![0]
  expect(feedList.ref).toBe(initial.ref)
  expect(feedList.data).toBe(feeds)
  expect(feedList.keyExtractor(saved, 0)).toBe(`${saved.did}-0`)
  const feedRow = feedList.renderItem({item: saved, index: 0})
  expect(feedRow.type).toBe(WizardFeedCard)
  expect(feedRow.props).toMatchObject({generator: saved, btnType: 'remove'})
  expect(ui.getByText('Edit Feeds')).toBeTruthy()
  expect(ui.getByLabelText('Close')).toBeTruthy()
  ui.unmount()
  // IS_WEB is constant per platform; remount to model the native app, not a
  // platform switch inside one React Compiler cache.
  mockWeb = false
  const nativeUi = render(
    <WizardEditListDialog
      {...props}
      state={{...props.state, currentStep: 'Details'}}
    />,
    {wrapper},
  )
  expect(nativeUi.queryByLabelText('Close')).toBeNull()
  const hidden = mockEditList.mock.lastCall![0]
  expect(hidden.data).toEqual([target, first])
  const legacyRow = hidden.renderItem({item: target, index: 0})
  expect(legacyRow.type).toBe(WizardFeedCard)
  expect(legacyRow.props).toMatchObject({generator: target, btnType: 'remove'})
  nativeUi.unmount()
})
