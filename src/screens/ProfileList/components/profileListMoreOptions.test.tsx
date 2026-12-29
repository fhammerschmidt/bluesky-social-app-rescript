import {type PropsWithChildren, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {MoreOptionsMenu} from './MoreOptionsMenu'

type Props = Parameters<typeof MoreOptionsMenu>[0]
type ItemProps = PropsWithChildren<{
  label: string
  onPress: () => void
  disabled?: boolean
}>
type PromptProps = {
  control: object
  title: string
  description: string
  onConfirm: () => void
}
type ActionProps = {
  cta: string
  onPress: () => void
  disabled: boolean
  color: string
}
type ReportProps = {
  control: object
  showSuccessToast: boolean
  subject: Record<PropertyKey, unknown>
}
type ShareProps = {
  control: object
  subject: {
    type: string
    uri: string
    authorDid: string
    url: string
    title: string
  }
}
type OptOptions = {
  list: object
  onSuccess: (action: 'optOut' | 'undo') => void
  onError: (error: unknown) => void
}

const mockTrace: unknown[][] = []
const mockItems = jest.fn((_p: ItemProps) => {})
const mockPrompt = jest.fn((_p: PromptProps) => {})
const mockAction = jest.fn((_p: ActionProps) => {})
const mockReport = jest.fn((_p: ReportProps) => {})
const mockShareSheet = jest.fn((_p: ShareProps) => {})
const mockEdit = jest.fn((_p: {control: object; list: object}) => {})
const mockTriggerButton = jest.fn((_p: Record<string, unknown>) => {})
const mockFailure = {raw: 'test failure'}
let mockSelf = false
let mockWeb = false
let mockCanBack = true
let mockPending = false
let mockReject: string | undefined
let mockOptOptions: OptOptions | undefined
let mockControlIndex = 0

const makeControl = (name: string) => ({
  open: () => {
    mockTrace.push(['open', name])
  },
})
const mockEditControl = makeControl('edit')
const mockDeleteControl = makeControl('delete')
const mockOptControl = makeControl('optout')
const mockShareControl = makeControl('share')
const mockReportControl = makeControl('report')
const mockControls = [
  mockEditControl,
  mockDeleteControl,
  mockOptControl,
  mockShareControl,
]
const mockRawTrigger = jest.fn()
const mockTriggerProps = {
  accessibilityLabel: 'menu label',
  testID: 'override',
  shape: 'square',
  onPress: mockRawTrigger,
}

const mockShareUrl = jest.fn((url: string) => {
  mockTrace.push(['share', url])
  return Promise.resolve()
})
const mockMetric = jest.fn((name: string, value: unknown) =>
  mockTrace.push(['metric', name, value]),
)
const mockAnalytics = {metric: mockMetric}
const mockToast = jest.fn((...args: unknown[]) =>
  mockTrace.push(['toast', ...args]),
)
const mockLogger = jest.fn((message: string, context: unknown) =>
  mockTrace.push(['log', message, context]),
)
const mockNavState = {routeNames: ['Home']}
const mockHomeAction = {type: 'NAVIGATE', payload: {name: 'Home'}}
const mockNavigation = {
  canGoBack: () => mockCanBack,
  goBack: () => mockTrace.push(['back']),
  dispatch: (action: unknown) => mockTrace.push(['dispatch', action]),
  getState: () => mockNavState,
}
const makeMutation = (name: string) =>
  jest.fn((p: unknown) => {
    mockTrace.push([name, p])
    if (mockReject === name) {
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Deliberate raw JS rejection oracle.
      return Promise.reject(mockFailure)
    }
    return Promise.resolve()
  })
const mockRemove = makeMutation('remove')
const mockDelete = makeMutation('delete')
const mockMute = makeMutation('mute')
const mockBlock = makeMutation('block')
const mockOptMutate = jest.fn((p: {referenceListOptOut?: string}) => {
  mockTrace.push(['optout', p])
  if (mockReject === 'optout') {
    mockOptOptions?.onError(mockFailure)
  } else {
    mockOptOptions?.onSuccess(p.referenceListOptOut ? 'undo' : 'optOut')
  }
})

const mockSymbol = Symbol('raw-list')
const mockCreator = {did: 'did:plc:a', handle: 'owner.test'}
const mockUri = 'at://did:plc:a/app.bsky.graph.list/list'
const mockBaseList = {
  uri: mockUri,
  creator: mockCreator,
  name: 'Named list',
  purpose: 'app.bsky.graph.defs#curatelist',
  $type: 'original-tag',
  extra: {retain: true},
  [mockSymbol]: 'symbol',
}
const mockConfig = {
  id: 'feed-id',
  type: 'list',
  value: mockUri,
  pinned: true,
  extra: {retain: true},
}
const mockUrl = 'https://bsky.app/profile/did:plc:a/lists/list'

jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return !mockWeb
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockSelf ? {did: 'did:plc:a'} : null}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, context: unknown) => mockLogger(message, context),
  },
}))
jest.mock('#/lib/sharing', () => ({
  shareUrl: (url: string) => mockShareUrl(url),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/lib/routes/NavigationActions', () => ({
  getHomeNavigationAction: (state: unknown, mode: string) => {
    mockTrace.push(['home', state, mode])
    return mockHomeAction
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () =>
    mockControls[mockControlIndex++ % mockControls.length],
}))
jest.mock('#/state/queries/preferences', () => ({
  useRemoveFeedMutation: () => ({mutateAsync: mockRemove}),
}))
jest.mock('#/state/queries/listQueries', () => ({
  useListBlockMutation: () => ({mutateAsync: mockBlock}),
  useListDeleteMutation: () => ({mutateAsync: mockDelete}),
  useListMuteMutation: () => ({mutateAsync: mockMute}),
  useReferenceListOptOutMutation: (p: OptOptions) => {
    mockOptOptions = p
    return {mutate: mockOptMutate, isPending: mockPending}
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (p: PropsWithChildren<Record<string, unknown>>) => {
    mockTriggerButton(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonIcon: () => <MockText>button icon</MockText>,
}))
jest.mock('#/components/Menu', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Trigger: ({
    children,
  }: {
    children: (v: {props: typeof mockTriggerProps}) => ReactNode
  }) => <MockView>{children({props: mockTriggerProps})}</MockView>,
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Group: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Item: (p: ItemProps) => {
    mockItems(p)
    return <MockView>{p.children}</MockView>
  },
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  ItemIcon: () => <MockText>menu icon</MockText>,
  Divider: () => <MockText>divider</MockText>,
}))
jest.mock('#/components/Prompt', () => ({
  Basic: (p: PromptProps) => {
    mockPrompt(p)
    return <MockText>{p.title}</MockText>
  },
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  TitleText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  DescriptionText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  Actions: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Action: (p: ActionProps) => {
    mockAction(p)
    return <MockText>{p.cta}</MockText>
  },
  Cancel: () => <MockText>cancel</MockText>,
}))
jest.mock('#/components/dialogs/lists/CreateOrEditListDialog', () => {
  const component = (p: {control: object; list: object}) => {
    'use no memo'
    mockEdit(p)
    return <MockText>edit dialog</MockText>
  }
  return {CreateOrEditListDialog: component, make: component}
})
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    useReportDialogControl: () => mockReportControl,
    ReportDialog: (p: ReportProps) => {
      mockReport(p)
      return <MockText>report dialog</MockText>
    },
  }
  return {...mock, make: mock.ReportDialog}
})
jest.mock('#/components/ShareDialog/ShareSheet', () => {
  const ShareSheet = (p: ShareProps) => {
    'use no memo'
    mockShareSheet(p)
    return <MockText>share sheet</MockText>
  }
  return {ShareSheet, make: ShareSheet}
})
jest.mock('#/components/icons/SvgIconArrowOutOfBox', () => ({
  ArrowOutOfBoxModified_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconDotGrid', () => ({
  DotGrid3x1_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPencil', () => ({
  PencilLine_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  PersonCheck_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPin', () => ({
  Pin_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconSpeaker', () => ({
  SpeakerVolumeFull_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconWarning', () => ({
  Warning_Stroke2_Corner0_Rounded: () => null,
}))

beforeAll(() => i18n.load({en, de}))
beforeEach(() => {
  i18n.activate('en')
  mockSelf = false
  mockWeb = false
  mockCanBack = true
  mockPending = false
  mockReject = undefined
  mockControlIndex = 0
  jest.clearAllMocks()
  mockTrace.length = 0
})

const flush = async () => {
  for (let i = 0; i < 6; i++) await Promise.resolve()
}
const pressItem = async (label: string) => {
  const item = mockItems.mock.calls.find(([p]) => p.label === label)?.[0]
  expect(item).toBeDefined()
  expect(item?.onPress()).toBeUndefined()
  await flush()
}
const pair = async (Component: typeof MoreOptionsMenu, props: Props) => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockControlIndex = 0
  const tree = await renderAsync(
    <I18nProvider i18n={i18n}>
      <Component {...props} />
    </I18nProvider>,
  )
  const trigger = mockTriggerButton.mock.calls.at(-1)?.[0]
  expect(trigger?.testID).toBe('override')
  expect(trigger?.shape).toBe('square')
  expect(trigger?.label).toBe('menu label')
  expect(trigger?.onPress).toBe(mockRawTrigger)
  const report = mockReport.mock.calls.at(-1)?.[0]
  expect(report?.control).toBe(mockReportControl)
  expect(report?.showSuccessToast).toBe(true)
  expect(report?.subject).toEqual({
    ...props.list,
    $type: 'app.bsky.graph.defs#listView',
  })
  expect(report?.subject[mockSymbol]).toBe('symbol')
  expect(report?.subject.creator).toBe(mockCreator)
  expect(mockEdit.mock.calls.at(-1)?.[0].list).toBe(props.list)
  if (mockWeb) expect(mockShareSheet).not.toHaveBeenCalled()
  else {
    const subject = mockShareSheet.mock.calls.at(-1)?.[0].subject
    expect(subject).toMatchObject({
      type: 'list',
      uri: mockUri,
      authorDid: mockCreator.did,
      url: mockUrl,
    })
    expect(subject?.title).toContain(mockBaseList.name)
    expect(subject?.title).toContain(mockCreator.handle)
  }
  return tree
}

it.each([true, false])(
  'preserves owner menu, native/web share and delete settlement (web=%s)',
  async web => {
    mockWeb = web
    mockSelf = true
    mockCanBack = !web
    const props: Props = {
      list: mockBaseList as unknown as Props['list'],
      savedFeedConfig: mockConfig,
    }
    const run = async (Component: typeof MoreOptionsMenu) => {
      const tree = await pair(Component, props)
      await pressItem(web ? 'Copy link to list' : 'Share via...')
      await pressItem('Edit list details')
      await pressItem('Delete list')
      const confirm = mockPrompt.mock.calls.at(-1)?.[0]
      expect(confirm?.control).toBe(mockDeleteControl)
      expect(confirm?.onConfirm()).toBeUndefined()
      await flush()
      expect(mockTrace).toEqual([
        web ? ['share', mockUrl] : ['open', 'share'],
        ['open', 'edit'],
        ['open', 'delete'],
        ['delete', {uri: mockUri}],
        ['remove', mockConfig],
        ['toast', 'List deleted'],
        ...(web
          ? [
              ['home', mockNavState, 'navigate'],
              ['dispatch', mockHomeAction],
            ]
          : [['back']]),
      ])
      await tree.unmountAsync()
    }
    await run(MoreOptionsMenu)
  },
)

it.each([false, true])(
  'preserves removal and moderation unpin catch boundary (failure=%s)',
  async failure => {
    const props: Props = {
      list: {
        ...mockBaseList,
        purpose: 'app.bsky.graph.defs#modlist',
      } as unknown as Props['list'],
      savedFeedConfig: mockConfig,
    }
    mockReject = failure ? 'remove' : undefined
    const run = async (Component: typeof MoreOptionsMenu) => {
      const tree = await pair(Component, props)
      await pressItem('Remove from my feeds')
      await pressItem('Unpin moderation list')
      expect(mockRemove).toHaveBeenCalledTimes(2)
      expect(mockRemove.mock.calls[0][0]).toBe(mockConfig)
      expect(mockLogger).toHaveBeenCalledTimes(failure ? 1 : 0)
      if (failure)
        expect(mockLogger).toHaveBeenCalledWith(
          'Failed to remove pinned list',
          {message: mockFailure},
        )
      await tree.unmountAsync()
    }
    await run(MoreOptionsMenu)
  },
)

it.each([false, true])(
  'preserves curate list unblock/unmute independently (failure=%s)',
  async failure => {
    const props: Props = {
      list: {
        ...mockBaseList,
        viewer: {blocked: 'at://blocked', muted: true},
      } as unknown as Props['list'],
    }
    const run = async (Component: typeof MoreOptionsMenu) => {
      const tree = await pair(Component, props)
      mockReject = failure ? 'block' : undefined
      await pressItem('Unblock list')
      mockReject = failure ? 'mute' : undefined
      await pressItem('Unmute list')
      expect(mockBlock).toHaveBeenCalledWith({uri: mockUri, block: false})
      expect(mockMute).toHaveBeenCalledWith({uri: mockUri, mute: false})
      expect(mockMetric).toHaveBeenCalledTimes(failure ? 0 : 2)
      if (!failure)
        expect(mockMetric).toHaveBeenCalledWith(
          'moderation:unsubscribedFromList',
          {listType: 'mute'},
        )
      await tree.unmountAsync()
    }
    await run(MoreOptionsMenu)
  },
)

it.each([
  {referenceListOptOut: undefined, failure: false},
  {referenceListOptOut: 'at://some/optout', failure: false},
  {referenceListOptOut: undefined, failure: true},
])(
  'preserves reference-list opt-out payload, dialog, raw error and localized share ($referenceListOptOut $failure)',
  async ({referenceListOptOut, failure}) => {
    const props: Props = {
      list: {
        ...mockBaseList,
        purpose: 'app.bsky.graph.defs#referencelist',
        viewer: {referenceListOptOut},
      } as unknown as Props['list'],
    }
    mockReject = failure ? 'optout' : undefined
    const run = async (Component: typeof MoreOptionsMenu) => {
      const tree = await pair(Component, props)
      await pressItem(i18n._('svXvA9'))
      await pressItem(i18n._(referenceListOptOut ? 'QpUzGc' : 'xELX2n'))
      const action = mockAction.mock.calls.at(-1)?.[0]
      expect(action?.cta).toBe(
        i18n._(referenceListOptOut ? 'W/O2yj' : 'xELX2n'),
      )
      expect(action?.color).toBe(referenceListOptOut ? 'primary' : 'negative')
      expect(action?.onPress()).toBeUndefined()
      expect(mockOptOptions?.list).toBe(props.list)
      expect(mockOptMutate).toHaveBeenCalledWith({referenceListOptOut})
      if (failure) {
        expect(mockLogger).toHaveBeenCalledWith(
          'Failed to update Starter Pack opt-out',
          {safeMessage: mockFailure},
        )
        expect(mockMetric).not.toHaveBeenCalled()
      } else {
        expect(mockMetric).toHaveBeenCalledWith('starterPack:optOut', {
          starterPack: mockUri,
          action: referenceListOptOut ? 'undo' : 'optOut',
        })
      }
      await tree.unmountAsync()
    }
    await run(MoreOptionsMenu)
    i18n.activate('de')
    await run(MoreOptionsMenu)
  },
)
