import {type ComponentProps, type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type NotificationSettingsPreference} from '#/state/queries/notifications/notificationSettingsQuery'
import {ChatNotificationDialogs} from './ChatNotificationDialogs'
import {PreferenceControls} from './PreferenceControls'
import {SettingPreview} from './SettingPreview'

type RawPreference = Record<PropertyKey, unknown>
type GroupProps = PropsWithChildren<{
  type: string
  values: string[]
  label: string
  onChange: (values: string[]) => void
  disabled?: boolean
}>
type ItemProps = {
  name: string
  label: string
  children?: React.ReactNode | ((state: {selected: boolean}) => React.ReactNode)
  highlightRow?: boolean
  style?: unknown
}
type DialogProps = ComponentProps<
  typeof import('#/components/dialogs/NotificationSettingsDialog').NotificationSettingsDialog
>
const mockGroup = jest.fn((_props: GroupProps) => {})
const mockItem = jest.fn((_props: ItemProps) => {})
const mockMetric = jest.fn((_name: string, _data: RawPreference) => {})
const mockMutate = jest.fn((_data: Record<string, RawPreference>) => {})
const mockDialog = jest.fn((_props: DialogProps) => {})
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
const mockTheme = {
  palette: {contrast_500: 'gray', contrast_300: 'silver'},
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    border_contrast_low: {borderColor: 'edge'},
  },
}
const mockPlatform = jest.fn(
  (props: {native: unknown; web: unknown}) => props.native,
)
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  platform: (props: {native: unknown; web: unknown}) => mockPlatform(props),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/state/queries/notifications/notificationSettingsQuery', () => ({
  useNotificationSettingsUpdateMutation: () => ({mutate: mockMutate}),
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockView testID="loader" />,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: () => null,
  ButtonText: () => null,
}))
jest.mock('#/components/Link', () => ({Link: () => null}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconEnvelope', () => ({
  Envelope_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMessage', () => ({
  Message_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/dialogs/NotificationSettingsDialog', () => {
  const make = (props: DialogProps) => {
    mockDialog(props)
    return (
      <MockView>
        <MockText>{props.titleText}</MockText>
        <MockText>{props.subtitleText}</MockText>
      </MockView>
    )
  }
  return {make, NotificationSettingsDialog: make}
})
jest.mock('#/components/forms/Toggle', () => ({
  Group: (props: GroupProps) => {
    mockGroup(props)
    return <MockView>{props.children}</MockView>
  },
  Item: (props: ItemProps) => {
    mockItem(props)
    return (
      <MockView>
        {typeof props.children === 'function'
          ? props.children({selected: true})
          : props.children}
      </MockView>
    )
  },
  RadioWithLabel: ({label}: {label: string}) => <MockText>{label}</MockText>,
  Platform: () => null,
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const pref = (value: RawPreference) => value as NotificationSettingsPreference
beforeEach(() => {
  jest.clearAllMocks()
  i18n.activate('en')
})
function group(type: string) {
  const value = mockGroup.mock.calls.findLast(([p]) => p.type === type)?.[0]
  if (!value) throw Error('Missing ' + type)
  return value
}

test('preview covers filters, no-filter, chat, unknown include and inherited presence; unknown does not read push', async () => {
  const cases: [RawPreference, string][] = [
    [{list: true, push: true, include: 'all'}, 'In-app, push, everyone'],
    [{list: true, push: false, include: 'all'}, 'In-app, everyone'],
    [{list: false, push: true, include: 'all'}, 'Push, everyone'],
    [{list: false, push: false, include: 'all'}, 'Off'],
    [
      {list: true, push: true, include: 'follows'},
      'In-app, push, people you follow',
    ],
    [
      {list: true, push: false, include: 'follows'},
      'In-app, people you follow',
    ],
    [{list: false, push: true, include: 'follows'}, 'Push, people you follow'],
    [{list: false, push: false, include: 'follows'}, 'Off'],
    [{list: true, push: true}, 'In-app, push'],
    [{list: true, push: false}, 'In-app'],
    [{list: false, push: true}, 'Push'],
    [{list: false, push: false}, 'Off'],
    [{push: true, include: 'all'}, 'Push, everyone'],
    [{push: false, include: 'follows'}, 'Off'],
    [{list: true, push: true, include: 'future'}, 'Off'],
  ]
  const inherited = Object.create({
    include: 'follows',
    list: true,
  }) as RawPreference
  inherited.push = true
  cases.push([inherited, 'In-app, push, people you follow'])
  const getPush = jest.fn(() => true)
  cases.push([
    {
      include: 'future',
      get push() {
        return getPush()
      },
    },
    'Off',
  ])
  const screen = await renderAsync(
    <Wrapper>
      <>
        <MockText testID="empty">
          <SettingPreview />
        </MockText>
        {cases.map(([value], i) => (
          <MockText key={i} testID={`case-${i}`}>
            <SettingPreview preference={pref(value)} />
          </MockText>
        ))}
      </>
    </Wrapper>,
  )
  for (const [i, [, label]] of cases.entries())
    expect(screen.getByTestId(`case-${i}`)).toHaveTextContent(label)
  expect(screen.getByTestId('empty')).toHaveTextContent('')
  expect(getPush).not.toHaveBeenCalled()
})

test('channels and filter mutation preserve native spread, symbols, getters and shared reference, disable filter and reject invalid selection', async () => {
  const symbol = Symbol('extra'),
    getter = jest.fn(() => 88)
  const record = Object.create({list: true, include: 'all'}) as RawPreference
  Object.defineProperties(record, {
    push: {value: true, enumerable: true},
    extra: {get: getter, enumerable: true},
    hidden: {value: 'not-copied', enumerable: false},
  })
  record[symbol] = 'keep'
  const screen = await renderAsync(
    <Wrapper>
      <PreferenceControls
        name="like"
        syncOthers={['quote', 'reply', 'like']}
        preference={pref(record)}
      />
    </Wrapper>,
  )
  expect(group('checkbox').values).toEqual(['list', 'push'])
  expect(group('radio')).toMatchObject({values: ['all'], disabled: false})
  expect(getter).not.toHaveBeenCalled()
  group('checkbox').onChange(['push'])
  expect(mockMetric).toHaveBeenLastCalledWith(
    'activityPreference:changeChannels',
    {name: 'like', push: true, list: false},
  )
  const update = mockMutate.mock.calls.at(-1)?.[0]
  expect(update?.like).toStrictEqual({
    push: true,
    extra: 88,
    list: false,
    [symbol]: 'keep',
  })
  expect(update?.like).toBe(update?.quote)
  expect(update?.quote).toBe(update?.reply)
  expect(getter).toHaveBeenCalledTimes(1)
  expect(Object.hasOwn(update?.like ?? {}, 'hidden')).toBe(false)
  expect(record.list).toBe(true)
  group('radio').onChange(['follows'])
  expect(mockMetric).toHaveBeenLastCalledWith(
    'activityPreference:changeFilter',
    {name: 'like', value: 'follows'},
  )
  const next = mockMutate.mock.calls.at(-1)?.[0]
  expect(next?.like).toStrictEqual({
    push: true,
    extra: 88,
    include: 'follows',
    [symbol]: 'keep',
  })
  expect(next?.like).toBe(next?.quote)
  expect(getter).toHaveBeenCalledTimes(2)
  const count = mockMutate.mock.calls.length
  expect(() => group('radio').onChange([])).toThrow('Invalid filter')
  expect(() => group('radio').onChange(['unknown'])).toThrow(Error)
  expect(mockMutate).toHaveBeenCalledTimes(count)
  await screen.rerenderAsync(
    <Wrapper>
      <PreferenceControls
        name="like"
        preference={pref({list: false, push: false, include: 'follows'})}
      />
    </Wrapper>,
  )
  expect(group('checkbox').values).toEqual([])
  expect(group('radio').disabled).toBe(true)
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Push notifications')).toBeNull()
})

test('loading, no-filter preferences and chat-only dialog controls keep exact optional list behavior and component props', async () => {
  const screen = await renderAsync(
    <Wrapper>
      <PreferenceControls name="chat" />
    </Wrapper>,
  )
  expect(screen.getByTestId('loader')).toBeTruthy()
  expect(mockGroup).not.toHaveBeenCalled()
  await screen.rerenderAsync(
    <Wrapper>
      <PreferenceControls
        name="chat"
        preference={pref({include: 'all', push: true})}
        allowDisableInApp={false}
      />
    </Wrapper>,
  )
  expect(screen.queryByTestId('loader')).toBeNull()
  expect(screen.queryByText('In-app notifications')).toBeNull()
  group('checkbox').onChange([])
  expect(mockMutate).toHaveBeenLastCalledWith({
    chat: {include: 'all', push: false},
  })
  expect(mockMetric).toHaveBeenLastCalledWith(
    'activityPreference:changeChannels',
    {name: 'chat', push: false},
  )
  mockGroup.mockClear()
  await screen.rerenderAsync(
    <Wrapper>
      <PreferenceControls
        name="verified"
        preference={pref({list: true, push: false})}
      />
    </Wrapper>,
  )
  expect(screen.getByText('In-app notifications')).toBeTruthy()
  expect(mockGroup.mock.calls.map(([p]) => p.type)).toEqual(['checkbox'])
  const chatControl: ComponentProps<
    typeof ChatNotificationDialogs
  >['chatControl'] = {
    id: 'chat',
    ref: {current: null},
    open: jest.fn(),
    close: jest.fn(),
  }
  const chatRequestControl: ComponentProps<
    typeof ChatNotificationDialogs
  >['chatRequestControl'] = {
    id: 'request',
    ref: {current: null},
    open: jest.fn(),
    close: jest.fn(),
  }
  await screen.rerenderAsync(
    <Wrapper>
      <ChatNotificationDialogs
        chatControl={chatControl}
        chatRequestControl={chatRequestControl}
      />
    </Wrapper>,
  )
  expect(screen.getByText('New messages')).toBeTruthy()
  expect(screen.getByText('New message requests')).toBeTruthy()
  expect(
    mockDialog.mock.calls.map(([p]) => [
      p.name,
      p.allowDisableInApp,
      p.control,
    ]),
  ).toEqual([
    ['chat', false, chatControl],
    ['chatRequest', false, chatRequestControl],
  ])
})

test('valid notification scope reads the push getter once for every channel combination', async () => {
  const cases = ['all', 'follows'].flatMap(include =>
    [true, false].flatMap(list =>
      [true, false].map(push => {
        const readPush = jest.fn(() => push)
        const readList = jest.fn(() => list)
        return {
          include,
          readPush,
          readList,
          preference: pref({
            include,
            get list() {
              return readList()
            },
            get push() {
              return readPush()
            },
          }),
        }
      }),
    ),
  )
  const screen = await renderAsync(
    <Wrapper>
      {cases.map(({preference}, index) => (
        <MockText key={index}>
          <SettingPreview preference={preference} />
        </MockText>
      ))}
    </Wrapper>,
  )
  for (const {readPush, readList} of cases) {
    expect(readList).toHaveBeenCalledTimes(1)
    expect(readPush).toHaveBeenCalledTimes(1)
  }
  await screen.unmountAsync()
})
