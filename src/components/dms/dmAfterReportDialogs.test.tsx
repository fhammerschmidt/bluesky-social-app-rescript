import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import {AfterReportConversationDialog} from './AfterReportConversationDialog'
import {AfterReportDialog} from './AfterReportDialog'

const mockEvents: unknown[] = []
const mockProfile: app.bsky.actor.defs.ProfileViewDetailed = {
  did: 'did:plc:reported',
  handle: 'reported.test',
}
const mockShadow = {...mockProfile, displayName: 'Shadow'}
let mockQuery: {
  data?: typeof mockProfile
  isPending: boolean
  isError: boolean
} = {data: mockProfile, isPending: false, isError: false}
let mockCloseCallback: (() => void) | undefined
const mockControl: DialogControlProps = {
  id: 'dialog',
  ref: {current: null},
  open: jest.fn(),
  close: jest.fn(callback => {
    mockEvents.push(['close'])
    mockCloseCallback = callback
  }),
}
const mockTheme = {atoms: {text_contrast_medium: {color: '#777'}}}
const mockBlock = jest.fn(() => {
  mockEvents.push(['block'])
  return Promise.resolve()
})
type MutationOptions = {onMutate: () => void; onError: () => void}
const mockLeaveOptions = jest.fn((_id: string, _options: MutationOptions) => {})
const mockLeave = jest.fn(() => {
  mockEvents.push(['leave'])
  mockLeaveOptions.mock.calls.at(-1)![1].onMutate()
})
const mockState = {routeNames: ['Messages']}
const mockAction = {type: 'REPLACE'}
const mockNavigation = {
  getState: () => mockState,
  dispatch: (action: unknown) => mockEvents.push(['dispatch', action]),
}
const mockNavigationAction = jest.fn(
  (_params: unknown, _state: unknown, _mode: string) => mockAction,
)
const mockShadowHook = jest.fn((_profile: unknown) => mockShadow)
const mockBlockHook = jest.fn((_shadow: unknown) => [mockBlock, jest.fn()])
const mockToast = jest.fn((message: string, options: unknown) =>
  mockEvents.push(['toast', message, options]),
)
type GroupProps = {
  label: string
  values: string[]
  onChange: (actions: string[]) => void
  children: React.ReactNode
}
const mockGroup = jest.fn((_props: GroupProps) => {})
type ItemProps = {
  name: string
  label: string
  disabled?: boolean
  children: React.ReactNode
}
const mockItem = jest.fn((_props: ItemProps) => {})
type ButtonProps = {
  label: string
  onPress: () => void
  size: string
  color: string
  children: React.ReactNode
}
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockOuter = jest.fn(
  (
    _props: PropsWithChildren<{
      control: DialogControlProps
      onClose?: () => void
    }>,
  ) => {},
)
jest.mock('#/alf', () => ({
  atoms: {},
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtMobile: true}),
  web: () => null,
  platform: ({native}: {native: string}) => native,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Dialog', () => ({
  Outer: (
    props: PropsWithChildren<{
      control: DialogControlProps
      onClose?: () => void
    }>,
  ) => {
    mockOuter(props)
    return <MockView>{props.children}</MockView>
  },
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  useDialogContext: () => mockControl,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: MockText,
}))
jest.mock('#/components/forms/Toggle', () => ({
  Group: (props: GroupProps) => {
    mockGroup(props)
    return <MockView>{props.children}</MockView>
  },
  Item: (props: ItemProps) => {
    mockItem(props)
    return <MockView>{props.children}</MockView>
  },
  Checkbox: () => null,
  LabelText: MockText,
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>loading</MockText>,
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getMessagesNavigationAction: (
    ...args: Parameters<typeof mockNavigationAction>
  ) => mockNavigationAction(...args),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: unknown) => mockShadowHook(profile),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: () => mockQuery,
  useProfileBlockMutationQueue: (shadow: unknown) => mockBlockHook(shadow),
}))
jest.mock('#/state/queries/messages/leaveConversation', () => ({
  useLeaveConvo: (id: string, options: MutationOptions) => {
    mockLeaveOptions(id, options)
    return {mutate: mockLeave}
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, options: unknown) => mockToast(message, options),
}))
const i18n = setupI18n({locale: 'en', messages: {en}})
const params = {convoId: 'convo', did: mockProfile.did}
const onClose = jest.fn()
const renderDialog = (
  conversation: boolean,
  screen: 'conversation' | 'list' = 'conversation',
) =>
  renderAsync(
    <I18nProvider i18n={i18n}>
      {conversation ? (
        <AfterReportConversationDialog
          control={mockControl}
          params={params}
          currentScreen={screen}
        />
      ) : (
        <AfterReportDialog
          control={mockControl}
          params={params}
          currentScreen={screen}
          onClose={onClose}
        />
      )}
    </I18nProvider>,
  )
const group = () => mockGroup.mock.calls.at(-1)![0]
const primary = () =>
  mockButton.mock.calls.filter(([props]) => props.label !== 'Close').at(-1)![0]
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockCloseCallback = undefined
  mockQuery = {data: mockProfile, isPending: false, isError: false}
})

it('keeps loading and error fallback distinct and preserves optional outer close callback', async () => {
  for (const conversation of [false, true]) {
    mockQuery = {isPending: true, isError: true}
    let r = await renderDialog(conversation)
    expect(r.getByText('loading')).toBeTruthy()
    expect(Reflect.has(mockOuter.mock.calls.at(-1)![0], 'onClose')).toBe(
      !conversation,
    )
    if (!conversation)
      expect(mockOuter.mock.calls.at(-1)![0].onClose).toBe(onClose)
    await r.unmountAsync()
    mockQuery = {isPending: false, isError: true, data: mockProfile}
    r = await renderDialog(conversation)
    expect(r.getByText('Report submitted')).toBeTruthy()
    expect(mockButton.mock.calls.at(-1)![0].size).toBe(
      conversation ? 'large' : 'small',
    )
    expect(mockButton.mock.calls.at(-1)![0].color).toBe('secondary')
    fireEvent.press(r.getByLabelText('Close'))
    expect(mockEvents.at(-1)).toEqual(['close'])
    await r.unmountAsync()
  }
  expect(mockBlockHook).not.toHaveBeenCalled()
})

it('preserves direct delete actions, array identity and deferred close/queue/navigation/toast order', async () => {
  const r = await renderDialog(false)
  expect(mockShadowHook.mock.calls.at(-1)![0]).toBe(mockProfile)
  expect(mockBlockHook.mock.calls.at(-1)![0]).toBe(mockShadow)
  expect(group().values).toEqual(['block', 'leave'])
  expect(primary().label).toBe('Block and delete')
  expect(primary().color).toBe('negative')
  fireEvent.press(r.getByLabelText(primary().label))
  expect(mockEvents).toEqual([['close']])
  act(() => mockCloseCallback!())
  expect(mockEvents).toEqual([
    ['close'],
    ['block'],
    ['leave'],
    ['dispatch', mockAction],
    ['toast', 'Conversation deleted', {type: 'success'}],
  ])
  expect(mockNavigationAction).toHaveBeenLastCalledWith(
    {animation: 'pop'},
    mockState,
    'replace',
  )
  const block = ['block']
  act(() => group().onChange(block))
  expect(group().values).toBe(block)
  expect(primary().label).toBe('Block user')
  mockEvents.length = 0
  fireEvent.press(r.getByLabelText(primary().label))
  act(() => mockCloseCallback!())
  expect(mockEvents).toEqual([
    ['close'],
    ['block'],
    ['toast', 'User blocked', {type: 'success'}],
  ])
  act(() => group().onChange([]))
  expect(primary()).toMatchObject({label: 'Done', color: 'primary'})
  mockEvents.length = 0
  fireEvent.press(r.getByLabelText(primary().label))
  act(() => mockCloseCallback!())
  expect(mockEvents).toEqual([['close']])
  await r.unmountAsync()
})

it('enforces only the original block/leave coupling, no navigation from list screen, and reports mutation error', async () => {
  const r = await renderDialog(true, 'list')
  expect(group().values).toEqual(['block', 'leave'])
  expect(mockItem.mock.calls.at(-1)![0].disabled).toBe(true)
  act(() => group().onChange(['leave']))
  expect(group().values).toEqual([])
  expect(mockItem.mock.calls.at(-1)![0].disabled).toBe(false)
  const leave = ['leave']
  act(() => group().onChange(leave))
  expect(group().values).toBe(leave)
  expect(primary().label).toBe('Leave conversation')
  act(() => group().onChange(['block']))
  expect(group().values).toEqual(['block', 'leave'])
  expect(primary().label).toBe('Block and leave')
  expect(mockItem.mock.calls.at(-1)![0].disabled).toBe(true)
  fireEvent.press(r.getByLabelText(primary().label))
  expect(mockEvents).toEqual([['close']])
  act(() => mockCloseCallback!())
  expect(mockEvents).toEqual([
    ['close'],
    ['block'],
    ['leave'],
    ['toast', 'Conversation left', {type: 'success'}],
  ])
  act(() => mockLeaveOptions.mock.calls.at(-1)![1].onError())
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Could not leave chat',
    {type: 'error'},
  ])
  expect(mockNavigationAction).not.toHaveBeenCalled()
  await r.unmountAsync()
})
