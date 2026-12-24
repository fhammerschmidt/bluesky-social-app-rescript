import {type PropsWithChildren, type ReactNode} from 'react'
import {Keyboard} from 'react-native'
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
import {
  WizardFeedCard,
  WizardProfileCard,
} from '#/components/StarterPack/Wizard/WizardListCard'
import {type app} from '#/lexicons'
import {StepProfiles} from './StepProfiles'

const target = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'target.test',
  displayName: 'Target',
} as app.bsky.actor.defs.ProfileView
const first = {
  did: 'did:plc:zzzzzzzzzzzzzzzzzzzzzzzz',
  handle: 'first.test',
  displayName: 'First',
} as app.bsky.actor.defs.ProfileView
const second = {
  did: 'did:plc:abcdefghijklmnopqrstuvwa',
  handle: 'second.test',
  displayName: 'Second',
} as app.bsky.actor.defs.ProfileView
const labeler = {
  did: 'did:plc:abcdefghijklmnopqrstuvwb',
  handle: 'labeler.test',
  displayName: 'Labeler',
  associated: {labeler: true},
} as app.bsky.actor.defs.ProfileView
const generator = {
  uri: `at://${target.did}/app.bsky.feed.generator/example`,
  did: first.did,
  cid: 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  indexedAt: '2026-01-02T03:04:05.000Z',
  displayName: 'Example feed',
  creator: first,
} as app.bsky.feed.defs.GeneratorView
const discover = {
  ...generator,
  uri: DISCOVER_FEED_URI,
  displayName: 'Discover',
} as app.bsky.feed.defs.GeneratorView
const moderationOpts = {} as ModerationOpts
const mockMetric = jest.fn((_name: string, _data: object) => {})
const mockDispatch = jest.fn((_action: WizardAction) => {})
const mockModerationUi = {blur: false, filter: false}
const mockModerateProfile = jest.fn((_profile: object, _opts: object) => ({
  ui: () => mockModerationUi,
}))
const mockModerateFeed = jest.fn((_feed: object, _opts: object) => ({
  ui: () => mockModerationUi,
}))
type ToggleProps = PropsWithChildren<{
  name: string
  label: string
  value: boolean
  disabled: boolean
  onChange: () => void
}>
const mockToggle = jest.fn((_props: ToggleProps) => {})
const mockAvatar = jest.fn((_props: object) => {})
let mockState: WizardState
let mockScreenReader = false
let mockTopPages: object | undefined
let mockAutocompleteData: object[] | undefined
let mockTopLoading = false
let mockSearching = false
const mockFetchNext = jest.fn(() => Promise.resolve(undefined))
const mockSearch = jest.fn((_query: object) => ({
  data: mockTopPages,
  fetchNextPage: mockFetchNext,
  isLoading: mockTopLoading,
}))
const mockAutocomplete = jest.fn(
  (_query: string, _maintainData: boolean, _limit: number) => ({
    data: mockAutocompleteData,
    isFetching: mockSearching,
  }),
)
type ListProps = {
  data?: object[]
  renderItem: (info: {item: object; index: number}) => ReactNode
  keyExtractor: (item: object) => string
  renderScrollComponent: (props: object) => {props: object}
  onEndReached?: () => void
  onEndReachedThreshold: number
  ListEmptyComponent: ReactNode
  keyboardShouldPersistTaps: string
  keyboardDismissMode: string
  disableFullWindowScroll: boolean
  sideBorders: boolean
}
const mockList = jest.fn((_props: ListProps) => {})
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: target.did}}),
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: (profile: object, opts: object) =>
    mockModerateProfile(profile, opts),
  moderateFeedGenerator: (feed: object, opts: object) =>
    mockModerateFeed(feed, opts),
}))
jest.mock('#/screens/StarterPack/Wizard/StarterPackWizardState', () => ({
  useWizardState: () => [mockState, mockDispatch],
}))
jest.mock('#/state/a11y', () => ({
  useA11y: () => ({screenReaderEnabled: mockScreenReader}),
}))
jest.mock('#/state/queries/actorSearchQueries', () => ({
  useActorSearch: (query: object) => mockSearch(query),
}))
jest.mock('#/state/queries/actor-autocomplete', () => ({
  useActorAutocompleteQuery: (...args: Parameters<typeof mockAutocomplete>) =>
    mockAutocomplete(...args),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: () => ({})}),
  useTheme: () => ({
    atoms: {
      border_contrast_medium: {borderColor: 'gray'},
      border_contrast_low: {borderColor: 'gray'},
      text_contrast_medium: {color: 'gray'},
    },
  }),
}))
jest.mock('#/components/forms/Toggle', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Item: (props: ToggleProps) => {
      'use no memo'
      mockToggle(props)
      return (
        <RN.Pressable
          accessibilityRole="checkbox"
          accessibilityLabel={props.label}
          accessibilityHint=""
          accessibilityState={{checked: props.value, disabled: props.disabled}}
          disabled={props.disabled}
          onPress={props.onChange}>
          {props.children}
        </RN.Pressable>
      )
    },
    Checkbox: () => null,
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
          accessibilityRole="button"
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
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: object) => {
    'use no memo'
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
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
    List: (props: ListProps) => {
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
        </View>
      )
    },
  }
})
function wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockState = {
    canNext: true,
    currentStep: 'Profiles',
    profiles: [target],
    profileLimit: 2,
    feeds: [],
    processing: false,
    transitionDirection: 'Forward',
    targetDid: target.did,
  }
  mockScreenReader = false
  mockTopPages = undefined
  mockAutocompleteData = undefined
  mockTopLoading = false
  mockSearching = false
  i18n.loadAndActivate({locale: 'en', messages})
})
test('profile card keeps analytics/keyboard/dispatch ordering and disabled target, opted-out and capacity decisions', () => {
  const keyboard = jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {})
  const props = {
    btnType: 'checkbox' as const,
    state: mockState,
    dispatch: mockDispatch,
    moderationOpts,
  }
  const ui = render(<WizardProfileCard {...props} profile={first} />, {wrapper})
  expect(mockToggle.mock.lastCall?.[0]).toMatchObject({
    name: 'Person toggle',
    label: 'Add First to Starter Pack',
    value: false,
    disabled: false,
  })
  expect(mockAvatar.mock.lastCall?.[0]).toEqual({
    size: 45,
    avatar: undefined,
    moderation: mockModerationUi,
    type: 'user',
  })
  expect(mockModerateProfile).toHaveBeenLastCalledWith(first, moderationOpts)
  fireEvent.press(ui.getByLabelText('Add First to Starter Pack'))
  expect(keyboard).toHaveBeenCalledTimes(1)
  expect(mockMetric).toHaveBeenLastCalledWith('starterPack:addUser', {})
  expect(mockDispatch.mock.lastCall?.[0]).toEqual({
    type: 'AddProfile',
    profile: first,
  })
  expect((mockDispatch.mock.lastCall?.[0] as {profile: object}).profile).toBe(
    first,
  )
  expect(keyboard.mock.invocationCallOrder[0]).toBeLessThan(
    mockMetric.mock.invocationCallOrder[0],
  )
  expect(mockMetric.mock.invocationCallOrder[0]).toBeLessThan(
    mockDispatch.mock.invocationCallOrder[0],
  )
  const full = {...mockState, profiles: [target, first]}
  ui.rerender(
    <WizardProfileCard
      {...props}
      profile={first}
      state={full}
      btnType="remove"
    />,
  )
  expect(mockToggle.mock.lastCall?.[0]).toMatchObject({
    value: true,
    disabled: true,
  })
  fireEvent.press(ui.getByLabelText('Remove'))
  expect(mockMetric).toHaveBeenLastCalledWith('starterPack:removeUser', {})
  expect(mockDispatch).toHaveBeenLastCalledWith({
    type: 'RemoveProfile',
    profileDid: first.did,
  })
  for (const blocked of [
    {profile: target, state: mockState},
    {profile: second, state: full},
    {profile: first, state: mockState, subjectOptedOut: true},
  ]) {
    ui.rerender(<WizardProfileCard {...props} {...blocked} />)
    expect(mockToggle.mock.lastCall?.[0].disabled).toBe(true)
    act(() => mockToggle.mock.lastCall?.[0].onChange())
  }
  expect(keyboard).toHaveBeenCalledTimes(2)
  expect(mockDispatch).toHaveBeenCalledTimes(2)
  expect(ui.getByText('Opted out')).toBeTruthy()
  ui.unmount()
  keyboard.mockRestore()
})
test('feed card preserves protected Discover, capacity and removal/add native item identity', () => {
  const keyboard = jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {})
  const props = {
    btnType: 'checkbox' as const,
    state: mockState,
    dispatch: mockDispatch,
    moderationOpts,
  }
  const ui = render(<WizardFeedCard {...props} generator={discover} />, {
    wrapper,
  })
  expect(mockToggle.mock.lastCall?.[0]).toMatchObject({
    name: 'Feed toggle',
    value: true,
    disabled: true,
  })
  act(() => mockToggle.mock.lastCall?.[0].onChange())
  expect(mockDispatch).not.toHaveBeenCalled()
  ui.rerender(<WizardFeedCard {...props} generator={generator} />)
  expect(mockModerateFeed).toHaveBeenLastCalledWith(generator, moderationOpts)
  expect(mockAvatar.mock.lastCall?.[0]).toEqual({
    size: 45,
    avatar: undefined,
    moderation: mockModerationUi,
    type: 'algo',
  })
  fireEvent.press(ui.getByLabelText('Add Example feed to Starter Pack'))
  expect(mockDispatch.mock.lastCall?.[0]).toEqual({
    type: 'AddFeed',
    feed: generator,
  })
  expect((mockDispatch.mock.lastCall?.[0] as {feed: object}).feed).toBe(
    generator,
  )
  const full = {
    ...mockState,
    feeds: [
      generator,
      discover,
      {
        ...generator,
        uri: `at://${target.did}/app.bsky.feed.generator/other`,
        displayName: 'Other',
      },
    ] as app.bsky.feed.defs.GeneratorView[],
  }
  ui.rerender(
    <WizardFeedCard
      {...props}
      state={full}
      generator={{
        ...generator,
        uri: `at://${target.did}/app.bsky.feed.generator/new`,
      }}
    />,
  )
  expect(mockToggle.mock.lastCall?.[0]).toMatchObject({
    value: false,
    disabled: true,
  })
  act(() => mockToggle.mock.lastCall?.[0].onChange())
  expect(mockDispatch).toHaveBeenCalledTimes(1)
  ui.rerender(<WizardFeedCard {...props} state={full} generator={generator} />)
  fireEvent.press(ui.getByLabelText('Remove Example feed from Starter Pack'))
  expect(mockDispatch).toHaveBeenLastCalledWith({
    type: 'RemoveFeed',
    feedUri: generator.uri,
  })
  expect(keyboard).toHaveBeenCalledTimes(2)
  ui.unmount()
  keyboard.mockRestore()
})
test('profiles step filters labeler accounts, passes raw opted-out card data, and retains search/pagination/accessibility and scroll render props', () => {
  mockTopPages = {pages: [{actors: [first, labeler, second]}]}
  mockAutocompleteData = [second, labeler]
  const ui = render(
    <StepProfiles
      moderationOpts={moderationOpts}
      optedOutDids={new Set([second.did])}
    />,
    {wrapper},
  )
  expect(mockSearch).toHaveBeenLastCalledWith({query: '*'})
  expect(mockAutocomplete).toHaveBeenLastCalledWith('', true, 12)
  expect(mockList.mock.lastCall?.[0].data).toEqual([first, second])
  expect(mockList.mock.lastCall?.[0].data?.[0]).toBe(first)
  expect(ui.getByText('Opted out')).toBeTruthy()
  expect(ui.queryByText('Labeler')).toBeNull()
  const list = mockList.mock.lastCall![0]
  expect(list).toMatchObject({
    keyboardShouldPersistTaps: 'handled',
    keyboardDismissMode: 'on-drag',
    disableFullWindowScroll: true,
    sideBorders: false,
    onEndReachedThreshold: 2,
  })
  expect(list.keyExtractor(first)).toBe(first.did)
  expect(list.keyExtractor(undefined as unknown as object)).toBe('')
  const raw = {testID: 'scroll', unrecognized: 'kept'}
  const element = list.renderScrollComponent(raw)
  expect(element.props).toEqual(raw)
  expect(element.props).not.toBe(raw)
  act(() => list.onEndReached?.())
  expect(mockFetchNext).toHaveBeenCalledTimes(1)
  fireEvent.changeText(ui.getByTestId('search'), 'sec')
  expect(mockAutocomplete).toHaveBeenLastCalledWith('sec', true, 12)
  expect(mockList.mock.lastCall?.[0].data).toEqual([second])
  expect(mockList.mock.lastCall?.[0].onEndReached).toBeUndefined()
  mockAutocompleteData = []
  ui.rerender(
    <StepProfiles
      moderationOpts={moderationOpts}
      optedOutDids={new Set([second.did])}
    />,
  )
  expect(
    ui.getByText('Nobody was found. Try searching for someone else.'),
  ).toBeTruthy()
  mockScreenReader = true
  fireEvent.press(ui.getByTestId('clear'))
  expect(mockList.mock.lastCall?.[0].data).toEqual([first, second])
  expect(mockList.mock.lastCall?.[0].onEndReached).toBeUndefined()
  expect(mockFetchNext).toHaveBeenCalledTimes(1)
  ui.unmount()
})
