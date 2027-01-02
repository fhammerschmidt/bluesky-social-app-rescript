import {type PropsWithChildren, useRef as mockUseRef} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {TID} from '@atproto/common-web'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {app, com} from '#/lexicons'
import {CreateListFromStarterPackDialog} from './CreateListFromStarterPackDialog'

type Props = Parameters<typeof CreateListFromStarterPackDialog>[0]
type P = Record<string, unknown>
type ButtonProps = PropsWithChildren<{
  label: string
  size: string
  color: string
  onPress: () => void
}>
type EditorProps = {
  control: unknown
  purpose: string
  onSave: (uri: string) => void
  initialValues: P
}
type Item = {subject: {did: string}}
type Write = {
  $type: string
  collection: string
  rkey: string
  value: {$type: string; list: string; subject: string; createdAt: string}
}
type ApplyParams = {repo: string; writes: Write[]}

const sourceUri = 'at://did:plc:s/app.bsky.graph.list/source'
const destinationUri = 'at://did:plc:owner/app.bsky.graph.list/created'
const packUri = 'at://did:plc:s/app.bsky.graph.starterpack/pack'
const mockPack = {
  uri: packUri,
  record: {name: 'Starter', description: 'Pack description'},
  list: {uri: sourceUri, avatar: 'pack-avatar'},
}
const mockOwner = {did: 'did:plc:owner'}
const mockTrace: unknown[][] = []
const mockOuter = jest.fn((_p: P) => {})
const mockScrollable = jest.fn((_p: P) => {})
const mockButton = jest.fn((_p: ButtonProps) => {})
const mockEditor = jest.fn((_p: EditorProps) => {})
let mockRootClosed: (() => void) | undefined
let mockLoadingClosed: (() => void) | undefined
const mockRootControl = {
  close: (callback?: () => void) => {
    mockTrace.push(['root-close'])
    mockRootClosed = callback
  },
  open: jest.fn(),
}
const mockCreateControl = {
  open: () => mockTrace.push(['create-open']),
  close: jest.fn(),
}
const mockLoadingControl = {
  open: () => mockTrace.push(['loading-open']),
  close: (callback: () => void) => {
    mockTrace.push(['loading-close'])
    mockLoadingClosed = callback
  },
}
const mockNavigate = jest.fn((...args: unknown[]) =>
  mockTrace.push(['navigate', ...args]),
)
const mockNavigation = {navigate: mockNavigate}
const mockInvalidate = jest.fn((options: unknown) => {
  mockTrace.push(['invalidate', options])
  return Promise.resolve()
})
const mockQueryClient = {invalidateQueries: mockInvalidate}
const mockMetric = jest.fn((...args: unknown[]) =>
  mockTrace.push(['metric', ...args]),
)
const mockAnalytics = {metric: mockMetric}
const mockToast = jest.fn((...args: unknown[]) =>
  mockTrace.push(['toast', ...args]),
)
const mockLog = jest.fn((...args: unknown[]) =>
  mockTrace.push(['log', ...args]),
)
const mockGetMembers = jest.fn(
  (_client: unknown, _uri: string): Promise<Item[]> => Promise.resolve([]),
)
const mockPdsCall = jest.fn(
  (_method: unknown, params: ApplyParams): Promise<unknown> => {
    mockTrace.push(['write', params.writes.length])
    return Promise.resolve(undefined)
  },
)
const mockAppCall = jest.fn(
  (_method: unknown, params: unknown): Promise<{items: Item[]}> => {
    mockTrace.push(['poll', params])
    return Promise.resolve({items: [{subject: {did: 'did:plc:a'}}]})
  },
)
const mockPdsClient = {call: mockPdsCall}
const mockAppviewClient = {call: mockAppCall}
const mockTheme = {atoms: {text_contrast_high: {color: 'text'}}}
let mockAccount: typeof mockOwner | null
let mockWeb = false
let mockControlCount = 0

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  platform: (p: {web: unknown; native: unknown}) =>
    mockWeb ? p.web : p.native,
  web: (s: unknown) => (mockWeb ? s : undefined),
}))
jest.mock('#/state/session', () => ({
  useAppviewClient: () => mockAppviewClient,
  usePdsClient: () => mockPdsClient,
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  getAllListMembers: (client: unknown, uri: string) =>
    mockGetMembers(client, uri),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const ref = mockUseRef<
      typeof mockCreateControl | typeof mockLoadingControl | null
    >(null)
    if (!ref.current)
      ref.current =
        mockControlCount++ === 0 ? mockCreateControl : mockLoadingControl
    return ref.current
  },
  Outer: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockOuter(p)
    return <MockView>{p.children}</MockView>
  },
  ScrollableInner: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockScrollable(p)
    return <MockView>{p.children}</MockView>
  },
  Handle: () => <MockText>handle</MockText>,
  Close: () => <MockText>close</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: (p: ButtonProps) => {
    'use no memo'
    mockButton(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonText: (p: PropsWithChildren) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/components/Typography', () => ({
  Text: (p: PropsWithChildren) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/components/Loader', () => ({
  Loader: (p: {size: string}) => <MockText>loading {p.size}</MockText>,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: (p: PropsWithChildren) => <MockView>{p.children}</MockView>,
}))
jest.mock('#/components/dialogs/lists/CreateOrEditListDialog', () => {
  const component = (p: EditorProps) => {
    'use no memo'
    mockEditor(p)
    return null
  }
  return {CreateOrEditListDialog: component, make: component}
})

const props = {
  control: mockRootControl,
  starterPack: mockPack,
} as unknown as Props
const element = (p = props) => (
  <I18nProvider i18n={i18n}>
    <CreateListFromStarterPackDialog {...p} />
  </I18nProvider>
)
const lastEditor = () => mockEditor.mock.lastCall![0]
const button = (label: string) =>
  mockButton.mock.calls.findLast(([p]) => p.label === label)![0]
const flush = async (fn: () => void) => {
  await act(async () => {
    fn()
    await Promise.resolve()
    await Promise.resolve()
  })
}
const elapsed = async (ms: number) => {
  await act(async () => {
    await jest.advanceTimersByTimeAsync(ms)
  })
}

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockRootClosed = undefined
  mockLoadingClosed = undefined
  mockControlCount = 0
  mockAccount = mockOwner
  mockWeb = false
  mockGetMembers.mockResolvedValue([])
  mockPdsCall.mockImplementation((_method, params) => {
    mockTrace.push(['write', params.writes.length])
    return Promise.resolve(undefined)
  })
  mockAppCall.mockImplementation((_method, params) => {
    mockTrace.push(['poll', params])
    return Promise.resolve({items: [{subject: {did: 'did:plc:a'}}]})
  })
  i18n.load({en, de})
  i18n.activate('en')
})
afterEach(() => {
  jest.useRealTimers()
  jest.restoreAllMocks()
})

test.each([false, true])(
  'keeps dialog props, localized text, prefilled values and platform buttons (web=%p)',
  async web => {
    mockWeb = web
    const rendered = await renderAsync(element())
    expect(mockOuter.mock.calls[0]?.[0]).toMatchObject({
      control: mockRootControl,
      testID: 'createListFromStarterPackDialog',
      nativeOptions: {preventExpansion: true},
    })
    expect(mockOuter.mock.lastCall?.[0]).toMatchObject({
      control: mockLoadingControl,
      nativeOptions: {preventDismiss: true},
    })
    expect(mockScrollable.mock.calls[0]?.[0].style).toEqual(
      web ? {maxWidth: 400} : undefined,
    )
    expect(lastEditor()).toMatchObject({
      control: mockCreateControl,
      purpose: 'app.bsky.graph.defs#curatelist',
      initialValues: {
        name: 'Starter',
        description: 'Pack description',
        avatar: 'pack-avatar',
      },
    })
    expect(button('Create list').size).toBe(web ? 'small' : 'large')
    expect(button('Cancel').size).toBe(web ? 'small' : 'large')
    button('Create list').onPress()
    expect(mockTrace).toEqual([['root-close']])
    mockRootClosed?.()
    expect(mockTrace).toEqual([['root-close'], ['create-open']])
    button('Cancel').onPress()
    expect(mockTrace.at(-1)).toEqual(['root-close'])
    expect(rendered.getByText('Adding members to list...')).toBeTruthy()
    await rendered.unmountAsync()
  },
)

test('101 members are prepared eagerly and written sequentially 50/50/1, polled, and closed only after the actual 3s delay', async () => {
  const rendered = await renderAsync(element())
  jest.useFakeTimers()
  jest.setSystemTime(new Date('2026-01-02T03:04:05.000Z'))
  let tid = 0
  const tidSpy = jest
    .spyOn(TID, 'nextStr')
    .mockImplementation(() => String(++tid))
  const members = Array.from({length: 101}, (_, i) => ({
    subject: {did: 'did:plc:m' + i},
  }))
  mockGetMembers.mockResolvedValueOnce(members)
  let release!: () => void
  mockPdsCall.mockImplementationOnce((_method, params) => {
    mockTrace.push(['write', params.writes.length])
    return new Promise(resolve => {
      release = () => resolve(undefined)
    })
  })
  mockAppCall.mockImplementationOnce((_method, params) => {
    mockTrace.push(['poll', params])
    return Promise.resolve({items: []})
  })
  await flush(() => lastEditor().onSave(destinationUri))
  expect(mockTrace[0]).toEqual(['loading-open'])
  expect(mockGetMembers).toHaveBeenLastCalledWith(mockAppviewClient, sourceUri)
  expect(tidSpy).toHaveBeenCalledTimes(101)
  expect(mockPdsCall).toHaveBeenCalledTimes(1)
  expect(mockPdsCall.mock.calls[0]?.[0]).toBe(com.atproto.repo.applyWrites)
  expect(mockPdsCall.mock.calls[0]?.[1].repo).toBe(mockOwner.did)
  expect(mockPdsCall.mock.calls[0]?.[1].writes).toHaveLength(50)
  expect(mockLoadingClosed).toBeUndefined()
  await flush(release)
  expect(mockPdsCall.mock.calls.map(([, p]) => p.writes.length)).toEqual([
    50, 50, 1,
  ])
  const writes = mockPdsCall.mock.calls.flatMap(([, p]) => p.writes)
  expect(writes.map(w => w.rkey)).toEqual(members.map((_, i) => String(i + 1)))
  expect(writes.map(w => w.value.subject)).toEqual(
    members.map(m => m.subject.did),
  )
  expect(writes[100]).toEqual({
    $type: 'com.atproto.repo.applyWrites#create',
    collection: 'app.bsky.graph.listitem',
    rkey: '101',
    value: {
      $type: 'app.bsky.graph.listitem',
      subject: 'did:plc:m100',
      list: destinationUri,
      createdAt: '2026-01-02T03:04:05.000Z',
    },
  })
  expect(mockAppCall).toHaveBeenCalledTimes(1)
  expect(mockAppCall.mock.lastCall?.[0]).toBe(app.bsky.graph.getList)
  expect(mockAppCall.mock.lastCall?.[1]).toEqual({
    list: destinationUri,
    limit: 1,
  })
  await elapsed(1000)
  expect(mockAppCall).toHaveBeenCalledTimes(2)
  await elapsed(1999)
  expect(mockMetric).not.toHaveBeenCalled()
  expect(mockLoadingClosed).toBeUndefined()
  await elapsed(1)
  expect(mockTrace.slice(-3)).toEqual([
    ['invalidate', {queryKey: ['list-members', destinationUri]}],
    [
      'metric',
      'starterPack:convertToList',
      {starterPack: packUri, memberCount: 101},
    ],
    ['loading-close'],
  ])
  expect(mockNavigate).not.toHaveBeenCalled()
  mockLoadingClosed?.()
  expect(mockNavigate).toHaveBeenLastCalledWith('ProfileList', {
    name: 'did:plc:owner',
    rkey: 'created',
  })
  jest.useRealTimers()
  await rendered.unmountAsync()
})

test('empty source still waits 3s and records zero without applying writes or polling', async () => {
  const rendered = await renderAsync(element())
  jest.useFakeTimers()
  await flush(() => lastEditor().onSave(destinationUri))
  expect(mockPdsCall).not.toHaveBeenCalled()
  expect(mockAppCall).not.toHaveBeenCalled()
  await elapsed(2999)
  expect(mockMetric).not.toHaveBeenCalled()
  await elapsed(1)
  expect(mockMetric).toHaveBeenLastCalledWith('starterPack:convertToList', {
    starterPack: packUri,
    memberCount: 0,
  })
  expect(mockLoadingClosed).toBeDefined()
  jest.useRealTimers()
  await rendered.unmountAsync()
})

test.each([false, true])(
  'missing account or source list skips work and immediately closes to navigate (account missing=%p)',
  async noAccount => {
    if (noAccount) mockAccount = null
    const p = noAccount
      ? props
      : {
          ...props,
          starterPack: {
            ...mockPack,
            list: undefined,
          } as unknown as Props['starterPack'],
        }
    const rendered = await renderAsync(element(p))
    lastEditor().onSave(destinationUri)
    expect(mockTrace).toEqual([['loading-open'], ['loading-close']])
    expect(mockGetMembers).not.toHaveBeenCalled()
    expect(mockMetric).not.toHaveBeenCalled()
    mockLoadingClosed?.()
    expect(mockNavigate).toHaveBeenLastCalledWith('ProfileList', {
      name: 'did:plc:owner',
      rkey: 'created',
    })
    await rendered.unmountAsync()
  },
)

test('first write failure keeps exact raw JS error, skips later chunks and still navigates', async () => {
  const rendered = await renderAsync(element())
  jest.useFakeTimers()
  const raw = {reason: Symbol('raw failure')}
  mockGetMembers.mockResolvedValueOnce(
    Array.from({length: 75}, (_, i) => ({subject: {did: 'did:plc:m' + i}})),
  )
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Preserve the original arbitrary JS rejection identity.
  mockPdsCall.mockRejectedValueOnce(raw)
  await flush(() => lastEditor().onSave(destinationUri))
  expect(mockPdsCall).toHaveBeenCalledTimes(1)
  expect(mockLog.mock.lastCall?.[0]).toBe('Failed to add members to list')
  expect(
    (mockLog.mock.lastCall?.[1] as {safeMessage: unknown}).safeMessage,
  ).toBe(raw)
  expect(mockToast).toHaveBeenLastCalledWith(
    'List created, but failed to add some members',
    {type: 'error'},
  )
  expect(mockMetric).not.toHaveBeenCalled()
  expect(mockInvalidate).not.toHaveBeenCalled()
  expect(mockTrace.at(-1)).toEqual(['loading-close'])
  mockLoadingClosed?.()
  expect(mockNavigate).toHaveBeenLastCalledWith('ProfileList', {
    name: 'did:plc:owner',
    rkey: 'created',
  })
  await elapsed(3000)
  jest.useRealTimers()
  await rendered.unmountAsync()
})

test('forwards a raw null avatar without collapsing it to undefined', async () => {
  const p = {
    ...props,
    starterPack: {
      ...mockPack,
      list: {...mockPack.list, avatar: null},
    } as unknown as Props['starterPack'],
  }
  const rendered = await renderAsync(element(p))
  expect(lastEditor().initialValues.avatar).toBeNull()
  await rendered.unmountAsync()
})
