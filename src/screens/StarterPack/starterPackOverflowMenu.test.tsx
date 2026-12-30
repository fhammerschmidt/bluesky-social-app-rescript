import {type PropsWithChildren, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {make as OverflowMenu} from './StarterPackOverflowMenu'

const cid = 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'
const indexedAt = '2026-01-02T03:04:05.000Z'
const owner = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'owner.test',
} satisfies app.bsky.actor.defs.ProfileViewBasic
const routeParams = {name: owner.handle, rkey: 'current'}
const list = {
  uri: `at://${owner.did}/app.bsky.graph.list/list`,
  cid,
  name: 'Current list',
  purpose: 'app.bsky.graph.defs#referencelist',
} satisfies app.bsky.graph.defs.ListViewBasic
const pack: app.bsky.graph.defs.StarterPackView = {
  $type: 'app.bsky.graph.defs#starterPackView',
  cid,
  indexedAt,
  creator: owner,
  uri: `at://${owner.did}/app.bsky.graph.starterpack/current`,
  list,
  record: {
    $type: 'app.bsky.graph.starterpack',
    name: 'Current pack',
    list: list.uri,
    createdAt: indexedAt,
  },
}
type Item = PropsWithChildren<{
  label: string
  onPress: () => void
  disabled?: boolean
  testID?: string
}>
type Button = PropsWithChildren<{
  label: string
  onPress: () => void
  disabled?: boolean
  testID?: string
  variant: string
  size: string
  color: string
  shape?: string
  hitSlop?: unknown
}>
type ReportProps = {
  control: object
  showSuccessToast: boolean
  subject: Record<PropertyKey, unknown>
}
type PromptProps = PropsWithChildren<{control: object}>
type OptOptions = {
  starterPack: object
  onSuccess: (action: 'optOut' | 'undo') => void
  onError: (error: unknown) => void
}
type DeleteOptions = {onSuccess: () => void; onError: (error: unknown) => void}
let mockTrace: unknown[][]
let mockOwner: boolean
let mockWeb: boolean
let mockWide: boolean
let mockDeletePending: boolean
let mockOptPending: boolean
let mockDeleteError: unknown
let mockCanBack: boolean
let mockIndex: number
let mockOptOptions: OptOptions
let mockDeleteOptions: DeleteOptions
let mockAfterClose: (() => void) | undefined
const mockItems = jest.fn((_props: Item) => {})
const mockButtons = jest.fn((_props: Button) => {})
const mockReport = jest.fn((_props: ReportProps) => {})
const mockPrompt = jest.fn((_props: PromptProps) => {})
const mockConvert = jest.fn(
  (_props: {control: object; starterPack: object}) => {},
)
const mockTrigger = jest.fn((_label: string) => {})
const mockRawTrigger = jest.fn()
const mockTriggerProps = {
  accessibilityLabel: 'raw menu label',
  testID: 'raw test id',
  variant: 'ghost',
  shape: 'square',
  color: 'raw',
  size: 'tiny',
  label: 'raw label',
  onPress: mockRawTrigger,
}
function control(name: string) {
  return {
    open: () => {
      mockTrace.push(['open', name])
    },
    close: (callback?: () => void) => {
      mockTrace.push(['close', name])
      mockAfterClose = callback
    },
  }
}
const mockReportControl = control('report'),
  mockDeleteControl = control('delete'),
  mockConvertControl = control('convert'),
  mockOptControl = control('optout')
const mockControls = [mockDeleteControl, mockConvertControl, mockOptControl]
const mockShare = jest.fn(() => {
  mockTrace.push(['share'])
})
const mockDelete = jest.fn((_params: object) => {
  mockTrace.push(['delete', _params])
})
const mockOpt = jest.fn((_params: object) => {
  mockTrace.push(['optout', _params])
})
const mockAnalytics = {
  metric: (name: string, props: unknown) => {
    mockTrace.push(['metric', name, props])
  },
}
const mockHome = {type: 'NAVIGATE', payload: {name: 'Home'}}
const mockState = {routeNames: ['Home']}
const mockNavigation = {
  navigate: (...args: unknown[]) => {
    mockTrace.push(['navigate', ...args])
  },
  canGoBack: () => mockCanBack,
  popToTop: () => {
    mockTrace.push(['pop'])
  },
  getState: () => mockState,
  dispatch: (action: unknown) => {
    mockTrace.push(['dispatch', action])
  },
}

jest.mock('#/state/queries/starterPackQueries', () => ({
  useDeleteStarterPackMutation: (options: DeleteOptions) => {
    mockDeleteOptions = options
    return {
      mutate: mockDelete,
      isPending: mockDeletePending,
      error: mockDeleteError,
    }
  },
  useReferenceListOptOutMutation: (options: OptOptions) => {
    mockOptOptions = options
    return {mutate: mockOpt, isPending: mockOptPending}
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({
    currentAccount: mockOwner
      ? {did: 'did:plc:abcdefghijklmnopqrstuvwx'}
      : undefined,
  }),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const [value] = jest
      .requireActual<typeof import('react')>('react')
      .useState(() => mockControls[mockIndex++])
    return value
  },
}))
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    useReportDialogControl: () => mockReportControl,
    ReportDialog: (props: ReportProps) => {
      'use no memo'
      mockReport(props)
      return null
    },
  }
  return {...mock, make: mock.ReportDialog}
})
jest.mock('#/components/dialogs/lists/CreateListFromStarterPackDialog', () => {
  const Dialog = (props: {control: object; starterPack: object}) => {
    'use no memo'
    mockConvert(props)
    return null
  }
  return {CreateListFromStarterPackDialog: Dialog, make: Dialog}
})
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getHomeNavigationAction: (state: unknown, method: string) => {
    mockTrace.push(['home', state, method])
    return mockHome
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => {
    mockTrace.push(['toast', ...args])
  },
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (...args: unknown[]) => {
      mockTrace.push(['log', ...args])
    },
  },
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key: string) => ({atom: key})}),
  useBreakpoints: () => ({gtMobile: mockWide}),
  useTheme: () => ({
    atoms: {
      border_contrast_medium: {borderColor: 'gray'},
      bg_contrast_25: {backgroundColor: 'gray'},
    },
    palette: {negative_400: 'red'},
  }),
}))
jest.mock('#/components/Menu', () => ({
  Root: MockView,
  Outer: MockView,
  Group: MockView,
  Trigger: ({
    label,
    children,
  }: {
    label: string
    children: (p: {props: typeof mockTriggerProps}) => ReactNode
  }) => {
    'use no memo'
    mockTrigger(label)
    return <MockView>{children({props: mockTriggerProps})}</MockView>
  },
  Item: (props: Item) => {
    'use no memo'
    mockItems(props)
    return <MockView>{props.children}</MockView>
  },
  ItemText: MockText,
  ItemIcon: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: Button) => {
    'use no memo'
    mockButtons(props)
    return <MockView>{props.children}</MockView>
  },
  ButtonText: MockText,
  ButtonIcon: () => null,
}))
jest.mock('#/components/Prompt', () => ({
  Outer: (props: PromptProps) => {
    'use no memo'
    mockPrompt(props)
    return <MockView>{props.children}</MockView>
  },
  TitleText: MockText,
  DescriptionText: MockText,
  Actions: MockView,
  Cancel: () => null,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconArrowOutOfBox', () => ({
  ArrowOutOfBoxModified_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid3x1_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconListSparkle', () => ({
  ListSparkle_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPencil', () => ({
  Pencil_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner0_Rounded: () => null,
}))
beforeEach(() => {
  jest.clearAllMocks()
  i18n.loadAndActivate({locale: 'en', messages: en})
  mockTrace = []
  mockOwner = false
  mockWeb = false
  mockWide = false
  mockDeletePending = false
  mockOptPending = false
  mockDeleteError = null
  mockCanBack = true
  mockIndex = 0
  mockAfterClose = undefined
})
function mount(starterPack = pack) {
  return render(
    <I18nProvider i18n={i18n}>
      <OverflowMenu
        starterPack={starterPack}
        routeParams={routeParams}
        onOpenShareDialog={mockShare}
      />
    </I18nProvider>,
  )
}
function item(label: string) {
  return mockItems.mock.calls.find(([p]) => p.label === label)?.[0]
}
function button(label: string) {
  return mockButtons.mock.calls.find(([p]) => p.label === label)?.[0]
}
test('owner menu preserves trigger spread order and actual route/control actions', () => {
  mockOwner = true
  mount()
  expect(mockTrigger).toHaveBeenCalledWith('Repost or quote post')
  expect(mockButtons.mock.calls[0][0]).toMatchObject({
    accessibilityLabel: 'raw menu label',
    testID: 'headerDropdownBtn',
    label: 'Open Starter Pack menu',
    variant: 'solid',
    color: 'secondary',
    size: 'small',
    shape: 'round',
    onPress: mockRawTrigger,
  })
  expect(mockItems.mock.calls.map(([p]) => p.label)).toEqual([
    'Edit Starter Pack',
    'Delete Starter Pack',
    'Create a list from this Starter Pack',
  ])
  item('Edit Starter Pack')?.onPress()
  item('Delete Starter Pack')?.onPress()
  item('Create a list from this Starter Pack')?.onPress()
  expect(mockTrace).toEqual([
    ['navigate', 'StarterPackEdit', {rkey: 'current'}],
    ['open', 'delete'],
    ['open', 'convert'],
  ])
  expect(mockConvert.mock.lastCall?.[0].starterPack === pack).toBe(true)
})
test('real report spread preserves enumerable unknown/symbol keys and getter reads', () => {
  const secret = Symbol('report')
  let reads = 0
  const raw = {
    ...pack,
    [secret]: 'symbol',
    get extra() {
      reads++
      return 'extra'
    },
  }
  mount(raw)
  const subject = mockReport.mock.lastCall![0].subject
  expect(subject[secret]).toBe('symbol')
  expect(subject.extra).toBe('extra')
  expect(subject.$type).toBe('app.bsky.graph.defs#starterPackView')
  expect(subject.record === pack.record).toBe(true)
  expect(subject === raw).toBe(false)
  expect(reads).toBe(1)
  expect(mockReport.mock.lastCall?.[0]).toMatchObject({
    control: mockReportControl,
    showSuccessToast: true,
  })
  expect(mockOptOptions.starterPack === raw).toBe(true)
  item('Share via...')?.onPress()
  item('Report Starter Pack')?.onPress()
  expect(mockTrace).toEqual([['share'], ['open', 'report']])
})
test('web copy label and locale updates match actual translation', () => {
  mockWeb = true
  const ui = mount()
  expect(item('Copy link to Starter Pack')).toBeTruthy()
  expect(ui.getByText('Copy link')).toBeTruthy()
  act(() => i18n.loadAndActivate({locale: 'de', messages: de}))
  expect(ui.queryByText('Copy link')).toBeNull()
})
test('delete request and success preserve two original metrics and deferred close navigation', () => {
  mockOwner = true
  mockCanBack = false
  mount()
  button('Yes, delete this Starter Pack')?.onPress()
  expect(mockTrace).toEqual([
    ['delete', {rkey: 'current', listUri: list.uri}],
    ['metric', 'starterPack:delete', {}],
  ])
  mockDeleteOptions.onSuccess()
  expect(mockTrace).toEqual([
    ['delete', {rkey: 'current', listUri: list.uri}],
    ['metric', 'starterPack:delete', {}],
    ['metric', 'starterPack:delete', {}],
    ['close', 'delete'],
  ])
  mockAfterClose?.()
  expect(mockTrace.slice(-2)).toEqual([
    ['home', mockState, 'navigate'],
    ['dispatch', mockHome],
  ])
})
test('missing list omits report and opt-out; delete logs only missing list', () => {
  mockOwner = true
  mount({...pack, list: undefined})
  expect(mockReport).not.toHaveBeenCalled()
  expect(mockPrompt).toHaveBeenCalledTimes(1)
  button('Yes, delete this Starter Pack')?.onPress()
  expect(mockTrace).toEqual([
    ['log', 'Unable to delete starterpack because list is missing'],
  ])
})
test('opt out keeps raw undefined, defers mutation until close, logs raw failures', () => {
  mount()
  item('Opt out of Starter Pack')?.onPress()
  button('Opt out of Starter Pack')?.onPress()
  expect(mockTrace).toEqual([
    ['open', 'optout'],
    ['close', 'optout'],
  ])
  mockAfterClose?.()
  const vars = mockOpt.mock.lastCall![0]
  expect(vars).toEqual({referenceListOptOut: undefined})
  expect(Object.hasOwn(vars, 'referenceListOptOut')).toBe(true)
  mockOptOptions.onSuccess('optOut')
  const raw = {error: Symbol('raw')}
  mockOptOptions.onError(raw)
  expect(mockTrace.slice(-4)).toEqual([
    ['metric', 'starterPack:optOut', {starterPack: pack.uri, action: 'optOut'}],
    ['toast', 'Opted out of Starter Pack'],
    ['log', 'Failed to update Starter Pack opt-out', {safeMessage: raw}],
    ['toast', 'Failed to update Starter Pack opt-out', {type: 'error'}],
  ])
  expect(
    (mockTrace.at(-2)?.[2] as {safeMessage: object}).safeMessage === raw,
  ).toBe(true)
})
test('undo opt-out keeps underlying URI, pending state, and native back path', () => {
  const uri =
    'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.graph.referenceListOptOut/entry'
  mockOptPending = true
  mockDeletePending = true
  mount({...pack, list: {...list, viewer: {referenceListOptOut: uri}}})
  expect(item('Undo opt-out from Starter Pack')?.disabled).toBe(true)
  expect(button('Undo opt-out')?.disabled).toBe(true)
  button('Undo opt-out')?.onPress()
  mockAfterClose?.()
  expect(mockOpt).toHaveBeenCalledWith({referenceListOptOut: uri})
  mockDeleteOptions.onSuccess()
  mockAfterClose?.()
  expect(mockTrace.at(-1)).toEqual(['pop'])
})
test('explicit null opt-out stays null rather than becoming undefined', () => {
  const nullableList = {
    ...list,
    viewer: {referenceListOptOut: null},
  } as unknown as typeof list
  mount({...pack, list: nullableList})
  button('Opt out of Starter Pack')?.onPress()
  mockAfterClose?.()
  expect(mockOpt).toHaveBeenCalledWith({referenceListOptOut: null})
})
test('raw delete errors preserve identity and falsy zero as original React child', () => {
  mockDeleteError = 0
  mount()
  const children = mockPrompt.mock.calls[0][0].children
  expect(Array.isArray(children) && children.includes(0)).toBe(true)
  const raw = Symbol('delete failure')
  mockDeleteOptions.onError(raw)
  expect(mockTrace).toEqual([
    ['log', 'Failed to delete Starter Pack', {safeMessage: raw}],
  ])
})
