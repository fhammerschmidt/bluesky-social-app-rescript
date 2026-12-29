import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  type StyleProp,
  Text as MockText,
  View as MockView,
  type ViewStyle,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEvent,
  renderAsync,
  renderHookAsync,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ConvoItem} from '#/state/messages/convo/ConvoStateTypes'
import {
  groupSystemMessages,
  type SystemMessageItem as GroupedItem,
} from '#/screens/Messages/components/groupSystemMessages'
import {type DialogControlProps} from '#/components/Dialog/types'
import {type chat} from '#/lexicons'
import {DateDivider} from './DateDivider'
import {MessageContextProvider, useIsWithinMessage} from './MessageContext'
import {
  MESSAGE_HIGHLIGHT_DURATION_MS,
  MessageRepliesProvider,
  useMessageReplies,
} from './MessageReplies'
import {ReportConversationDialog} from './ReportConversationDialog'
import {SystemMessageItem} from './SystemMessageItem'

const mockTheme = {
  atoms: {text_contrast_medium: {color: '#777'}},
  palette: {primary_500: '#b00'},
}
const mockLinks: unknown[] = []
const mockButtons: unknown[] = []
const mockReport: unknown[] = []
let mockInviteControl: DialogControlProps | null
const mockInviteOpen = jest.fn()
const control: DialogControlProps = {
  id: 'c',
  ref: {current: null},
  open: mockInviteOpen,
  close: () => {},
}
jest.mock('#/alf', () => ({
  atoms: {
    w_full: {width: '100%'},
    flex_row: {flexDirection: 'row'},
    align_center: {alignItems: 'center'},
    justify_center: {justifyContent: 'center'},
    px_md: {paddingHorizontal: 12},
    mt_md: {marginTop: 12},
    mr_2xs: {marginRight: 2},
    text_xs: {fontSize: 12},
    text_center: {textAlign: 'center'},
  },
  useTheme: () => mockTheme,
  platform: ({default: value}: {default: string}) => value,
  tokens: {gradients: {}},
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/env', () => ({IS_INTERNAL: false}))
jest.mock('#/logger', () => ({logger: {warn: () => {}}}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (icon: unknown) => icon,
}))
jest.mock('expo-localization', () => ({
  getCalendars: () => [{uses24hourClock: true}],
}))
jest.mock('#/screens/Messages/components/InviteLinkDialogProvider', () => ({
  useInviteLinkDialog: () => mockInviteControl,
}))
jest.mock('#/components/Link', () => ({
  Link: (
    props: PropsWithChildren<{
      label: string
      style: StyleProp<ViewStyle>
      accessibilityHint: string
      to: string
    }>,
  ) => {
    mockLinks.push(props)
    return (
      <MockView
        testID="systemLink"
        accessibilityLabel={props.label}
        accessibilityHint={props.accessibilityHint}
        style={props.style}>
        {props.children}
      </MockView>
    )
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<{
      label: string
      style: StyleProp<ViewStyle>
      onPress: () => void
    }>,
  ) => {
    mockButtons.push(props)
    return (
      <MockPressable
        testID="systemButton"
        accessibilityLabel={props.label}
        accessibilityHint="Opens invite link"
        onPress={props.onPress}
        style={props.style}>
        {props.children}
      </MockPressable>
    )
  },
}))
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    ReportDialog: (props: unknown) => {
      mockReport.push(props)
      return <MockView testID="reportDialog" />
    },
  }
  return {...mock, make: mock.ReportDialog}
})

const alice: chat.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:alice',
  handle: 'alice.test',
  displayName: 'Alice',
}
const bob: chat.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:bob',
  handle: 'bob.test',
  displayName: 'Bob',
}
const date = '2026-01-10T12:00:00Z'
const message: chat.bsky.convo.defs.MessageView = {
  id: 'm',
  rev: 'r',
  text: 'Hi',
  sender: {did: bob.did},
  sentAt: date,
}
const makeSystem = (
  id: string,
  sentAt: chat.bsky.convo.defs.SystemMessageView['sentAt'] = date,
  data: chat.bsky.convo.defs.SystemMessageView['data'] = {
    $type: 'chat.bsky.convo.defs#systemMessageDataCreateJoinLink',
  },
): GroupedItem => ({
  type: 'system-message',
  key: id,
  message: {id, rev: 'r', sentAt, data},
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const wrap = (element: React.ReactElement) => (
  <I18nProvider i18n={i18n}>{element}</I18nProvider>
)
beforeEach(() => {
  i18n.activate('en')
  mockLinks.length = 0
  mockButtons.length = 0
  mockReport.length = 0
  mockInviteControl = null
  mockInviteOpen.mockClear()
})

it('preserves the message context default and provider value', async () => {
  const outer = await renderHookAsync(useIsWithinMessage)
  const inner = await renderHookAsync(useIsWithinMessage, {
    wrapper: MessageContextProvider,
  })
  try {
    expect(outer.result.current).toBe(false)
    expect(inner.result.current).toBe(true)
  } finally {
    await outer.unmountAsync()
    await inner.unmountAsync()
  }
})

it('retains staged reply identity, successful scroll flash, repeated highlights and cleanup', async () => {
  jest.useFakeTimers()
  const timerSpy = jest.spyOn(globalThis, 'setTimeout')
  const clearSpy = jest.spyOn(globalThis, 'clearTimeout')
  const raw = jest.fn((id: string) => id === 'loaded')
  const wrapper = ({children}: PropsWithChildren) => (
    <MessageRepliesProvider scrollToMessage={raw}>
      {children}
    </MessageRepliesProvider>
  )
  const h = await renderHookAsync(useMessageReplies, {wrapper})
  try {
    expect(h.result.current.replyTo).toBeNull()
    const {setReply, clearReply, scrollToMessage} = h.result.current
    act(() => setReply(message))
    expect(h.result.current.replyTo).toBe(message)
    expect(h.result.current.setReply).toBe(setReply)
    expect(h.result.current.clearReply).toBe(clearReply)
    expect(h.result.current.scrollToMessage).toBe(scrollToMessage)
    act(() => clearReply())
    expect(h.result.current.replyTo).toBeNull()
    act(() => scrollToMessage('missing'))
    expect(h.result.current.highlightedMessage).toBeNull()
    act(() => scrollToMessage('loaded'))
    expect(h.result.current.highlightedMessage).toStrictEqual({
      id: 'loaded',
      key: 1,
    })
    act(() => jest.advanceTimersByTime(MESSAGE_HIGHLIGHT_DURATION_MS - 1))
    act(() => scrollToMessage('loaded'))
    expect(h.result.current.highlightedMessage).toStrictEqual({
      id: 'loaded',
      key: 2,
    })
    act(() => jest.advanceTimersByTime(1))
    expect(h.result.current.highlightedMessage).toStrictEqual({
      id: 'loaded',
      key: 2,
    })
    act(() => jest.advanceTimersByTime(MESSAGE_HIGHLIGHT_DURATION_MS - 1))
    expect(h.result.current.highlightedMessage).toBeNull()
    act(() => scrollToMessage('loaded'))
  } finally {
    const index = timerSpy.mock.calls.findLastIndex(
      ([, delay]) => delay === MESSAGE_HIGHLIGHT_DURATION_MS,
    )
    const last = timerSpy.mock.results[index]?.value
    try {
      await h.unmountAsync()
      expect(last).toBeDefined()
      expect(clearSpy).toHaveBeenCalledWith(last)
    } finally {
      timerSpy.mockRestore()
      clearSpy.mockRestore()
      jest.useRealTimers()
    }
  }
})

it('groups runs of four, preserves exact references and stable keys, and splits at local day boundaries', () => {
  const run = [
    makeSystem('a'),
    makeSystem('b'),
    makeSystem('c'),
    makeSystem('d'),
  ]
  const result = groupSystemMessages(run)
  expect(result).toHaveLength(2)
  expect(result[0]).toStrictEqual({
    type: 'system-message-date-divider',
    key: 'system-message-date-divider:a',
    sentAt: date,
  })
  const group = result[1]
  expect(group.type).toBe('system-message-group')
  if (group.type === 'system-message-group') {
    expect(group.key).toBe('system-message-group:a')
    group.items.forEach((item, i) => expect(item).toBe(run[i]))
  }
  expect(groupSystemMessages([...run, makeSystem('e')])[1].key).toBe(group.key)
  const short = groupSystemMessages(run.slice(0, 3))
  expect(short[1]).toBe(run[0])
  const next = makeSystem('next', '2026-01-11T12:00:00Z')
  const split = groupSystemMessages([...run, next])
  expect(split.at(-1)).toBe(next)
  expect(split.at(-2)?.type).toBe('system-message-date-divider')
  const ordinary: ConvoItem = {type: 'message', key: 'm', message}
  const adjacent = groupSystemMessages([ordinary, ...run])
  expect(adjacent[0]).toBe(ordinary)
  expect(adjacent[1].type).toBe('system-message-group')
})

it('renders translated local date and time dividers', async () => {
  jest.useFakeTimers()
  jest.setSystemTime(new Date(2026, 0, 10, 12, 0))
  try {
    const today = await renderAsync(
      wrap(<DateDivider date={new Date(2026, 0, 10, 10, 30).toISOString()} />),
    )
    expect(today.getByText('Today at 10:30')).toBeTruthy()
    await today.unmountAsync()
    const yesterday = await renderAsync(
      wrap(<DateDivider date={new Date(2026, 0, 9, 10, 30).toISOString()} />),
    )
    expect(yesterday.getByText('Yesterday at 10:30')).toBeTruthy()
    await yesterday.unmountAsync()
  } finally {
    jest.useRealTimers()
  }
})

it('renders real system descriptors and forwards the correct link or invite callback', async () => {
  const profiles = new Map([[bob.did, bob]])
  const added = makeSystem('add', date, {
    $type: 'chat.bsky.convo.defs#systemMessageDataAddMember',
    role: 'standard',
    member: {did: bob.did},
    addedBy: {did: alice.did},
  })
  const h = await renderAsync(
    wrap(<SystemMessageItem item={added} relatedProfiles={profiles} />),
  )
  try {
    expect(h.getByText('Bob was added to the group')).toBeTruthy()
    expect(mockLinks.at(-1)).toMatchObject({
      to: '/profile/bob.test',
      label: 'Bob was added to the group',
      accessibilityHint: 'Opens profile',
    })
    mockInviteControl = control
    await h.rerenderAsync(
      wrap(
        <SystemMessageItem
          item={makeSystem('invite')}
          relatedProfiles={profiles}
        />,
      ),
    )
    expect(h.getByText('Invite link created')).toBeTruthy()
    expect(mockButtons.at(-1)).toMatchObject({onPress: mockInviteOpen})
    fireEvent.press(h.getByTestId('systemButton'))
    expect(mockInviteOpen).toHaveBeenCalledTimes(1)
    mockInviteControl = null
    await h.rerenderAsync(
      wrap(
        <SystemMessageItem
          item={makeSystem('invite')}
          relatedProfiles={profiles}
        />,
      ),
    )
    expect(h.queryByTestId('systemButton')).toBeNull()
  } finally {
    await h.unmountAsync()
  }
})

it('forwards the report subject and callbacks without invoking any mutation', async () => {
  const onAfterSubmit = jest.fn()
  const h = await renderAsync(
    <ReportConversationDialog
      control={control}
      convoId="c"
      did={bob.did}
      onAfterSubmit={onAfterSubmit}
    />,
  )
  try {
    expect(h.getByTestId('reportDialog')).toBeTruthy()
    expect(mockReport.at(-1)).toStrictEqual({
      control,
      subject: {convoId: 'c', did: bob.did},
      onAfterSubmit,
    })
    expect(onAfterSubmit).not.toHaveBeenCalled()
  } finally {
    await h.unmountAsync()
  }
})
