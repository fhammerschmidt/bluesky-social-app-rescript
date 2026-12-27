import {
  type ComponentRef,
  createElement as mockCreateElement,
  createRef,
  type PropsWithChildren,
  type ReactNode,
  useRef as mockUseRef,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  type TextInput,
  View as MockView,
} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {sanitizeHandle} from '#/lib/strings/handles'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import type * as bsky from '#/types/bsky'
import {ChatProfileTabs} from './ChatProfileTabs'
import {EmptyMemberList} from './components/EmptyMemberList'
import {GroupChatProfileCard} from './components/GroupChatProfileCard'
import {ProfileCardSkeleton} from './components/ProfileCardSkeleton'
import {UserLabel} from './components/UserLabel'
import {UserSearchInput} from './components/UserSearchInput'
const owner = {
  did: 'did:plc:owner' as const,
  handle: 'owner.test' as const,
  displayName: 'Owner',
  associated: {
    chat: {allowIncoming: 'all' as const, allowGroupInvites: 'all' as const},
  },
}
const alice = {
  did: 'did:plc:alice' as const,
  handle: 'alice.test' as const,
  displayName: 'Alice',
  associated: {
    chat: {allowIncoming: 'all' as const, allowGroupInvites: 'all' as const},
    labeler: true,
  },
}
const opts: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let mockThemeName = 'light'
let mockWeb = true
const mockTheme = {
  atoms: {
    bg: {backgroundColor: '#fff'},
    text: {color: '#111'},
    text_contrast_high: {color: '#222'},
    text_contrast_low: {color: '#333'},
    border_contrast_low: {borderColor: '#bbb'},
  },
  palette: {primary_500: '#b00', contrast_300: '#ccc', contrast_500: '#999'},
}
const mockIcon = jest.fn((_props: unknown) => {})
const mockAvatar = jest.fn((_props: unknown) => {})
const mockPlaceholder = jest.fn((_props: unknown) => {})
const mockItem = jest.fn((_props: unknown) => {})
const mockCheck = jest.fn()
const mockScrollToEnd = jest.fn((_params: unknown) => {})
const mockAnimatedRef = Object.assign(jest.fn(), {
  current: {scrollToEnd: mockScrollToEnd},
})
const mockSharedSet = jest.fn((_value: unknown) => {})
const mockRaf = jest.fn((_callback: (time: number) => void) => 1)
const mockScroll = jest.fn(
  (_props: {
    ref: unknown
    onScroll: (event: {nativeEvent: {contentOffset: {x: number}}}) => void
  }) => {},
)
const mockLayout = jest.fn(
  (_props: {
    onLayout: (event: {nativeEvent: {layout: {width: number}}}) => void
  }) => {},
)
jest.mock('#/alf', () => ({
  atoms: {},
  platform: (p: {default: unknown}) => p.default,
  useTheme: () => ({...mockTheme, name: mockThemeName}),
  web: (p: unknown) => (mockWeb ? p : undefined),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/icons/SvgIconMagnifyingGlass', () => ({
  MagnifyingGlass_Stroke2_Corner0_Rounded: (props: unknown) => {
    mockIcon(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Header: ({children}: PropsWithChildren) => children,
  Avatar: (props: unknown) => {
    mockAvatar(props)
    return null
  },
  AvatarPlaceholder: (props: unknown) => {
    mockPlaceholder(props)
    return null
  },
  NameAndHandlePlaceholder: () => null,
  NamePlaceholder: () => null,
  Name: ({profile}: {profile: {displayName?: string}}) =>
    mockCreateElement(MockText, null, profile.displayName),
  Handle: ({profile}: {profile: {handle: string}}) =>
    mockCreateElement(MockText, null, profile.handle),
}))
jest.mock('#/components/forms/Toggle', () => ({
  Item: (props: {
    children: (state: {disabled: boolean; selected: boolean}) => ReactNode
    disabled: boolean
  }) => {
    mockItem(props)
    return props.children({disabled: props.disabled, selected: false})
  },
  Checkbox: () => {
    mockCheck()
    return mockCreateElement(MockText, null, 'checkbox')
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
const mockOpts = opts
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: PropsWithChildren<Parameters<typeof mockLayout>[0]>) => {
      mockLayout(props)
      return mockCreateElement(MockView, null, props.children)
    },
  },
  useAnimatedRef: () => mockAnimatedRef,
  useSharedValue: (_initial: number) =>
    mockUseRef({set: (value: number) => mockSharedSet(value)}).current,
}))
jest.mock('#/view/com/pager/DraggableScrollView', () => ({
  DraggableScrollView: (
    props: PropsWithChildren<Parameters<typeof mockScroll>[0]>,
  ) => {
    mockScroll(props)
    return mockCreateElement(MockView, null, props.children)
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
  }: {
    label: string
    onPress: () => void
    children: (state: unknown) => ReactNode
  }) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: label, onPress},
      children({hovered: false, pressed: false, focused: false}),
    ),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = true
  mockThemeName = 'light'
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})

test('member label, empty state and profile skeleton preserve original display and avatar size', async () => {
  const result = await renderAsync(
    wrap(
      <>
        <UserLabel message="Members" />
        <EmptyMemberList message="No members" />
        <ProfileCardSkeleton />
      </>,
    ),
  )
  expect(result.getByText('Members')).toBeTruthy()
  expect(result.getByText('No members')).toBeTruthy()
  expect(result.getByText('(╯°□°)╯︵ ┻━┻')).toBeTruthy()
  expect(mockPlaceholder.mock.lastCall?.[0]).toEqual({size: 42})
})

test('search input retains controlled text, keyboard appearance, real focus interaction and Escape', async () => {
  const inputRef = createRef<ComponentRef<typeof TextInput>>()
  const onChangeText = jest.fn(),
    onEscape = jest.fn()
  const show = (value: string) =>
    wrap(
      <UserSearchInput
        value={value}
        inputRef={inputRef}
        onChangeText={onChangeText}
        onEscape={onEscape}
      />,
    )
  const result = await renderAsync(show('abc'))
  const input = result.getByLabelText('Search profiles')
  expect(input.props).toMatchObject({
    value: 'abc',
    placeholder: 'Search for people',
    keyboardAppearance: 'light',
    maxLength: 50,
    returnKeyType: 'search',
    clearButtonMode: 'while-editing',
    autoFocus: true,
  })
  expect(mockIcon.mock.lastCall?.[0]).toMatchObject({fill: '#ccc'})
  fireEvent.changeText(input, 'abcd')
  expect(onChangeText).toHaveBeenLastCalledWith('abcd')
  fireEvent(input, 'focus')
  expect(mockIcon.mock.lastCall?.[0]).toMatchObject({fill: '#b00'})
  fireEvent(input, 'blur')
  expect(mockIcon.mock.lastCall?.[0]).toMatchObject({fill: '#ccc'})
  fireEvent(input, 'keyPress', {nativeEvent: {key: 'Enter'}})
  expect(onEscape).not.toHaveBeenCalled()
  fireEvent(input, 'keyPress', {nativeEvent: {key: 'Escape'}})
  expect(onEscape).toHaveBeenCalledTimes(1)
  mockThemeName = 'dark'
  mockWeb = false
  await result.rerenderAsync(show('abcd'))
  expect(
    result.getByLabelText('Search profiles').props.keyboardAppearance,
  ).toBe('dark')
})

test('group profile card uses exact SDK moderation and invite eligibility reasons, raw profile identity', async () => {
  const show = (profile: bsky.profile.AnyProfileView) =>
    wrap(<GroupChatProfileCard profile={profile} moderationOpts={opts} />)
  const result = await renderAsync(show(owner))
  expect(mockItem.mock.lastCall?.[0]).toMatchObject({
    disabled: false,
    name: owner.did,
    label: 'Owner',
  })
  expect(mockAvatar.mock.lastCall?.[0]).toMatchObject({
    profile: owner,
    moderationOpts: opts,
    size: 44,
    disabledPreview: true,
  })
  expect(result.getByText('checkbox')).toBeTruthy()
  const blocked = {
    ...owner,
    viewer: {blocking: 'at://did:plc:viewer/app.bsky.graph.block/b' as const},
  }
  await result.rerenderAsync(show(blocked))
  expect(
    result.getByText('You have blocked this account and can’t add them.'),
  ).toBeTruthy()
  expect(mockItem.mock.lastCall?.[0]).toMatchObject({
    disabled: true,
    label: 'Owner. You have blocked this account and can’t add them.',
  })
  expect(result.queryByText('checkbox')).toBeNull()
  await result.rerenderAsync(show({...owner, viewer: {blockedBy: true}}))
  expect(
    result.getByText('This account has blocked you and can’t be added.'),
  ).toBeTruthy()
  await result.rerenderAsync(
    show({
      ...owner,
      associated: {chat: {allowIncoming: 'all', allowGroupInvites: 'none'}},
    }),
  )
  expect(
    result.getByText(`${sanitizeHandle(owner.handle, '@')} can’t be added`),
  ).toBeTruthy()
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  await result.rerenderAsync(show({...blocked}))
  const translated = i18n._.bind(i18n)
  expect(
    result.getByText(
      translated({
        id: 'lAlJmX',
        message: 'You have blocked this account and can’t add them.',
      }),
    ),
  ).toBeTruthy()
})

test('profile tabs preserve animated ref identity, requestAnimationFrame scrolling, exact geometry and remove actions', async () => {
  const raf = jest
    .spyOn(globalThis, 'requestAnimationFrame')
    .mockImplementation(mockRaf)
  try {
    const onRemove = jest.fn()
    const profiles = [owner, alice]
    const result = await renderAsync(
      wrap(
        <ChatProfileTabs
          testID="picker"
          profiles={profiles}
          onRemove={onRemove}
        />,
      ),
    )
    expect(mockScroll.mock.lastCall?.[0].ref).toBe(mockAnimatedRef)
    expect(result.getByTestId(`picker-selector-${owner.did}`)).toBeTruthy()
    expect(mockRaf).toHaveBeenCalledTimes(1)
    mockRaf.mock.lastCall?.[0](0)
    expect(mockScrollToEnd).toHaveBeenCalledWith({animated: true})
    mockScroll.mock.lastCall?.[0].onScroll({
      nativeEvent: {contentOffset: {x: 1.5}},
    })
    expect(mockSharedSet).toHaveBeenLastCalledWith(2)
    mockScroll.mock.lastCall?.[0].onScroll({
      nativeEvent: {contentOffset: {x: -0.5}},
    })
    expect(Object.is(mockSharedSet.mock.lastCall?.[0], -0)).toBe(true)
    mockLayout.mock.lastCall?.[0].onLayout({
      nativeEvent: {layout: {width: 137}},
    })
    expect(mockSharedSet).toHaveBeenLastCalledWith(137)
    fireEvent.press(result.getByLabelText('Remove Alice from group chat'))
    expect(onRemove).toHaveBeenCalledWith(alice.did)
    await result.rerenderAsync(
      wrap(
        <ChatProfileTabs
          testID="picker"
          profiles={[owner]}
          onRemove={onRemove}
        />,
      ),
    )
    expect(result.queryByLabelText('Remove Alice from group chat')).toBeNull()
    expect(mockRaf).toHaveBeenCalledTimes(2)
  } finally {
    raf.mockRestore()
  }
})
