import {
  LayoutAnimation,
  Pressable as MockPressable,
  Text as MockText,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {TimeElapsed} from '#/view/com/util/TimeElapsed'
import {type ButtonContext, type ButtonProps} from '#/components/Button'
import {type LinkProps} from '#/components/Link'
import {EditedIcon, EditedLabel} from '#/components/Post/Edited'
import {PostRepliedTo} from '#/components/Post/PostRepliedTo'
import {PostTopic} from '#/components/Post/PostTopic'
import {ShowMoreTextButton} from '#/components/Post/ShowMoreTextButton'

let mockCurrentAccount: {did: string} | undefined
let mockRoute: {name: string; params?: {value: unknown} | null} = {name: 'Home'}
let mockTick = 0
const mockState: ButtonContext = {
  hovered: false,
  focused: false,
  pressed: false,
  disabled: false,
  interacting: false,
}
const mockEvents: string[] = []
const mockTheme = {
  scheme: 'light',
  atoms: {
    text_contrast_medium: {color: '#123456'},
    text_contrast_high: {color: '#234567'},
    text: {color: '#345678'},
    text_link: {color: '#456789'},
  },
  palette: {primary_500: '#567890', primary_600: '#678901'},
}

jest.mock('#/alf', () => ({
  atoms: {text_sm: {fontSize: 12}, leading_snug: {lineHeight: 14}},
  useTheme: () => mockTheme,
  native: (value: unknown) => value,
  web: (value: unknown) => value,
  flatten: (style: unknown) =>
    jest
      .requireActual<typeof import('react-native')>('react-native')
      .StyleSheet.flatten(style as never),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockCurrentAccount}),
}))
jest.mock('#/state/ShellState', () => ({useTickEveryMinute: () => mockTick}))
jest.mock('@react-navigation/native', () => ({useRoute: () => mockRoute}))
jest.mock('#/components/ProfileHoverCard', () => ({
  ProfileHoverCard: ({
    children,
    did,
  }: {
    children: React.ReactNode
    did: string
  }) => <MockText testID={`hover:${did}`}>{children}</MockText>,
}))
jest.mock('#/view/com/util/UserInfoText', () => ({
  UserInfoText: ({did, attr}: {did: string; attr: string}) => (
    <MockText>{`${attr}:${did}`}</MockText>
  ),
  make: ({did, attr}: {did: string; attr: string}) => (
    <MockText>{`${attr}:${did}`}</MockText>
  ),
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))
jest.mock('#/env', () => ({IS_WEB: true}))
jest.mock('#/components/Link', () => ({
  Link: ({children, to, label}: LinkProps) => (
    <MockPressable
      testID={typeof to === 'string' ? to : undefined}
      accessibilityLabel={label}
      accessibilityHint="">
      {typeof children === 'function' ? children(mockState) : children}
    </MockPressable>
  ),
  InlineLinkText: ({
    children,
    label,
    to,
    onPress,
  }: {
    children: React.ReactNode
    label: string
    to: string
    onPress: (event: {stopPropagation: () => void}) => void
  }) => (
    <MockText
      testID={to}
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={() => onPress({stopPropagation: () => mockEvents.push('stop')})}>
      {children}
    </MockText>
  ),
}))
jest.mock('#/components/Button', () => ({
  Button: ({label, children, onPress, style}: ButtonProps) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}
      style={style}>
      {typeof children === 'function' ? children(mockState) : children}
    </MockPressable>
  ),
}))

const local = setupI18n({
  locale: 'de',
  messages: {
    de: {
      ...de,
      fMPkxb: 'Mehr anzeigen',
      ifYc6D: '<0><1/></0> antwortete',
      wvP61I: 'Antwortete dir',
      '+tnbgX': 'Blockiert',
      '0BWo2g': 'Antwortete einem Beitrag',
    },
  },
})
const wrap = (element: React.ReactElement) => (
  <I18nProvider i18n={local}>{element}</I18nProvider>
)

beforeEach(() => {
  mockCurrentAccount = undefined
  mockRoute = {name: 'Home'}
  mockTick = 0
  mockEvents.length = 0
})

it('renders a translated nested hover card, own-reply and blocked/not-found labels', async () => {
  const screen = await renderAsync(
    wrap(<PostRepliedTo parentAuthor="did:plc:a" />),
  )
  expect(screen.getByTestId('hover:did:plc:a')).toBeTruthy()
  expect(screen.getByText('displayName:did:plc:a')).toBeTruthy()
  expect(screen.getByText(/antwortete/)).toBeTruthy()
  mockCurrentAccount = {did: 'did:plc:a'}
  await screen.rerenderAsync(wrap(<PostRepliedTo parentAuthor="did:plc:a" />))
  expect(screen.getByText('Antwortete dir')).toBeTruthy()
  await screen.rerenderAsync(
    wrap(
      <PostRepliedTo
        parentAuthor="did:plc:a"
        isParentBlocked
        isParentNotFound
      />,
    ),
  )
  expect(screen.getByText('Blockiert')).toBeTruthy()
  await screen.rerenderAsync(
    wrap(<PostRepliedTo parentAuthor={undefined} isParentNotFound />),
  )
  expect(screen.getByText('Antwortete einem Beitrag')).toBeTruthy()
  await screen.rerenderAsync(wrap(<PostRepliedTo parentAuthor={undefined} />))
  expect(screen.toJSON()).toBeNull()
})

it('uses the normalized current topic and stops propagation only on a topic link', async () => {
  mockRoute = {name: 'TopicFeed', params: {value: 'CAFÉ'}}
  const screen = await renderAsync(wrap(<PostTopic value={'cafe\u0301'} />))
  expect(screen.getByText('cafe\u0301')).toBeTruthy()
  expect(screen.queryByTestId('/topic?value=cafe%CC%81')).toBeNull()
  mockRoute = {name: 'TopicFeed', params: null}
  await screen.rerenderAsync(wrap(<PostTopic value={'cafe\u0301'} trending />))
  fireEvent.press(screen.getByTestId('/topic?value=cafe%CC%81'))
  expect(mockEvents).toEqual(['stop'])
})

it('links to edit history with both labels and keeps disabled icons noninteractive', async () => {
  const post = {
    author: {did: 'did:plc:a', handle: 'alice.test'},
    uri: 'at://did:plc:a/app.bsky.feed.post/abc',
  }
  const route = '/profile/alice.test/post/abc/edit-history'
  const screen = await renderAsync(wrap(<EditedIcon post={post} />))
  expect(screen.getByTestId(route)).toBeTruthy()
  await screen.rerenderAsync(wrap(<EditedLabel post={post} />))
  expect(screen.getByTestId(route)).toBeTruthy()
  await screen.rerenderAsync(wrap(<EditedIcon post={post} linkDisabled />))
  expect(screen.queryByTestId(route)).toBeNull()
})

it('configures layout animation before forwarding the show-more press', async () => {
  const animation = jest
    .spyOn(LayoutAnimation, 'configureNext')
    .mockImplementation(() => {
      mockEvents.push('animation')
    })
  try {
    const screen = await renderAsync(
      wrap(<ShowMoreTextButton onPress={() => mockEvents.push('press')} />),
    )
    fireEvent.press(screen.getByText('Mehr anzeigen'))
    expect(mockEvents).toEqual(['animation', 'press'])
  } finally {
    animation.mockRestore()
  }
})

it('keeps elapsed time stable until timestamp or tick changes', async () => {
  const format = jest.fn(
    (_i18n, timestamp: string) => timestamp + ':' + mockTick,
  )
  const screen = await renderAsync(
    wrap(
      <TimeElapsed timestamp="a" timeToString={format}>
        {({timeElapsed}) => <MockText>{timeElapsed}</MockText>}
      </TimeElapsed>,
    ),
  )
  expect(screen.getByText('a:0')).toBeTruthy()
  mockTick = 1
  await screen.rerenderAsync(
    wrap(
      <TimeElapsed timestamp="a" timeToString={format}>
        {({timeElapsed}) => <MockText>{timeElapsed}</MockText>}
      </TimeElapsed>,
    ),
  )
  expect(screen.getByText('a:1')).toBeTruthy()
  await screen.rerenderAsync(
    wrap(
      <TimeElapsed timestamp="b" timeToString={format}>
        {({timeElapsed}) => <MockText>{timeElapsed}</MockText>}
      </TimeElapsed>,
    ),
  )
  expect(screen.getByText('b:1')).toBeTruthy()
  expect(format).toHaveBeenCalledTimes(3)
})
