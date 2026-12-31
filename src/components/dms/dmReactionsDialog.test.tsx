import {useImperativeHandle as mockUseImperativeHandle} from 'react'
import {
  LayoutAnimation,
  ScrollView as MockScrollView,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {type chat} from '#/lexicons'
import {groupReactions, ReactionsDialog} from './ReactionsDialog'

const mockEvents: unknown[] = []
const mockTheme = {atoms: {}, palette: {contrast_50: '#aaa'}}
const mockScrollTo = jest.fn()
const mockOuter = jest.fn((_props: {onClose: () => void}) => {})
const mockClose = jest.fn(() => mockEvents.push(['close']))
const mockControl: DialogControlProps = {
  id: 'dialog',
  ref: {current: null},
  open: jest.fn(),
  close: mockClose,
}
let mockPromise = () => Promise.resolve<unknown>(undefined)
const mockRemove = jest.fn(function (this: unknown, id: string, value: string) {
  mockEvents.push(['remove', this, id, value])
  return mockPromise()
})
const mockConvo = {removeReaction: mockRemove}
const mockToast = jest.fn((message: string) =>
  mockEvents.push(['toast', message]),
)
let mockNative = true
const mockAccount = {did: 'did:plc:self'}
jest.mock('#/alf', () => ({
  atoms: {},
  platform: ({default: value}: {default: unknown}) => value,
  useTheme: () => mockTheme,
  web: (style: unknown) => (mockNative ? null : style),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return !mockNative
  },
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useMaybeProfileShadow: () => undefined,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/messages/convo/convoProvider', () => ({
  useConvoActive: () => mockConvo,
}))
jest.mock('#/components/Toast', () => ({
  show: (text: string) => mockToast(text),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/view/com/util/UserAvatar', () => ({UserAvatar: () => null}))
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => ({
  Outer: (props: {onClose: () => void; children: React.ReactNode}) => {
    mockOuter(props)
    return <MockView>{props.children}</MockView>
  },
  Close: () => null,
  Handle: () => null,
  ScrollableInner: ({
    header,
    children,
  }: {
    header: React.ReactNode
    children: React.ReactNode
  }) => (
    <MockView>
      {header}
      {children}
    </MockView>
  ),
}))
type ScrollProps = {
  ref: React.Ref<{scrollTo: typeof mockScrollTo}>
  children: React.ReactNode
  onScroll: (event: unknown) => void
  onLayout: (event: unknown) => void
}
jest.mock('#/view/com/pager/DraggableScrollView', () => ({
  DraggableScrollView: ({ref, children, onScroll, onLayout}: ScrollProps) => {
    mockUseImperativeHandle(ref, () => ({scrollTo: mockScrollTo}))
    return (
      <MockScrollView testID="scroll" onLayout={onLayout} onScroll={onScroll}>
        {children}
      </MockScrollView>
    )
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en}})
type Reaction = chat.bsky.convo.defs.ReactionView
const time = '2026-01-01T12:00:00Z' as const
const self = {
  did: 'did:plc:self' as const,
  handle: 'self.test',
  displayName: 'Self',
}
const other = {
  did: 'did:plc:other' as const,
  handle: 'other.test',
  displayName: 'Other',
}
const missing = {did: 'did:plc:missing' as const}
const reaction = (value: string, sender: Reaction['sender']): Reaction => ({
  value,
  sender,
  createdAt: time,
})
const message = {id: 'm', rev: 'r', sender: other, text: 'hi', sentAt: time}
const relatedProfiles = new Map([
  [self.did, self],
  [other.did, other],
] as [string, chat.bsky.actor.defs.ProfileViewBasic][])
const renderDialog = (reactions: Reaction[]) =>
  renderAsync(
    <I18nProvider i18n={i18n}>
      <ReactionsDialog
        control={mockControl}
        relatedProfiles={relatedProfiles}
        message={{...message, reactions}}
      />
    </I18nProvider>,
  )
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockPromise = () => Promise.resolve()
  mockNative = true
  jest.spyOn(LayoutAnimation, 'configureNext').mockImplementation(() => {
    mockEvents.push(['layout'])
  })
})
afterEach(() => jest.restoreAllMocks())

it('groups in Map insertion order, skips holes, preserves sender references and exact result shape', () => {
  const values = [
    reaction('❤️', other),
    reaction('__proto__', self),
    reaction('❤️', self),
    reaction('✨', missing),
  ]
  const sparse = new Array<Reaction>(values.length)
  sparse[0] = values[0]
  sparse[2] = values[2]
  sparse[3] = values[3]
  expect(groupReactions(undefined)).toEqual([])
  expect(groupReactions(sparse)).toStrictEqual([
    {key: '❤️', value: '❤️', senders: [other, self], count: 2},
    {key: '✨', value: '✨', senders: [missing], count: 1},
  ])
  const grouped = groupReactions(values)
  expect(grouped.map(item => [item.value, item.count])).toEqual([
    ['❤️', 2],
    ['__proto__', 1],
    ['✨', 1],
  ])
  expect(grouped[0].senders[0]).toBe(other)
  expect(grouped[0].senders[1]).toBe(self)
  expect(values).toHaveLength(4)
})

it('orders own reactions first, keeps missing-profile counts, scrolls partially visible tabs, and resets vanished selected tab', async () => {
  for (const native of [true, false]) {
    mockNative = native
    mockEvents.length = 0
    mockScrollTo.mockClear()
    const r = await renderDialog([
      reaction('✨', other),
      reaction('❤️', self),
      reaction('✨', missing),
    ])
    expect(r.getByText('All 3')).toBeTruthy()
    expect(r.getByText('✨ 2')).toBeTruthy()
    expect(r.queryByText('@missing.test')).toBeNull()
    expect(r.getByText('Self')).toBeTruthy()
    expect(r.getByText('Other')).toBeTruthy()
    const all = r.getByRole('tab', {selected: true})
    const heart = r.getByText('❤️ 1')
    fireEvent(all, 'layout', {nativeEvent: {layout: {x: 0, width: 40}}})
    fireEvent(heart, 'layout', {nativeEvent: {layout: {x: 100, width: 40}}})
    fireEvent(r.getByTestId('scroll'), 'layout', {
      nativeEvent: {layout: {width: 80}},
    })
    fireEvent.press(heart)
    expect(mockScrollTo).toHaveBeenLastCalledWith({x: 84, animated: true})
    expect(r.queryByText('Other')).toBeNull()
    fireEvent.press(r.getByHintText('Tap to remove your ❤️ reaction'))
    expect(mockEvents).toEqual([['layout'], ['remove', mockConvo, 'm', '❤️']])
    expect(r.getByText('Other')).toBeTruthy()
    fireEvent(r.getByTestId('scroll'), 'scroll', {
      nativeEvent: {contentOffset: {x: 70}, layoutMeasurement: {width: 80}},
    })
    fireEvent.press(r.getByText('All 3'))
    expect(mockScrollTo).toHaveBeenLastCalledWith({x: 0, animated: true})
    await r.unmountAsync()
  }
})

it('closes before issuing the final removal, and handles native Promise rejection without replacing receiver', async () => {
  mockPromise = () => Promise.reject(new Error('original'))
  const r = await renderDialog([reaction('❤️', self)])
  fireEvent.press(r.getByHintText('Tap to remove your ❤️ reaction'))
  expect(mockEvents).toEqual([['close'], ['remove', mockConvo, 'm', '❤️']])
  await act(async () => {
    await Promise.resolve()
  })
  expect(mockToast).toHaveBeenCalledWith('Failed to remove emoji reaction')
  await r.unmountAsync()
})
