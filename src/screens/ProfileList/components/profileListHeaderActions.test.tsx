import {type PropsWithChildren, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {Header} from './ProfileListHeader'
import {SubscribeMenu} from './SubscribeMenu'

type HeaderProps = Parameters<typeof Header>[0]
type ButtonProps = PropsWithChildren<{
  testID?: string
  label?: string
  onPress?: () => unknown
  disabled?: boolean
  color?: string
}>
type PromptProps = {
  control: object
  title: string
  description: string
  onConfirm: () => Promise<unknown>
  confirmButtonCta: string
  confirmButtonColor?: string
}
type HeaderViewProps = PropsWithChildren<{
  creator: object
  href: string
  isOwner: boolean
  avatarType: string
  purpose: string
}>
type RichProps = {value: {text: string; facets?: unknown}; style: unknown}
const mockTrace: unknown[][] = []
const mockButtons = jest.fn((_p: ButtonProps) => {})
const mockPrompts = jest.fn((_p: PromptProps) => {})
const mockHeader = jest.fn((_p: HeaderViewProps) => {})
const mockRich = jest.fn((_p: RichProps) => {})
const mockMore = jest.fn((_p: {list: object}) => {})
const mockFailure = {raw: 'failure'}
let mockReject: string | undefined
let mockThrowConfirm = false
let mockThrowToast = false
let mockPending: string | undefined
let mockSelf = true
const mockMute = jest.fn((p: unknown) => {
  mockTrace.push(['mute', p])
  if (mockReject === 'mute') {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Deliberate raw JS rejection oracle.
    return Promise.reject(mockFailure)
  }
  return Promise.resolve()
})
const mockBlock = jest.fn((p: unknown) => {
  mockTrace.push(['block', p])
  if (mockReject === 'block') {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Deliberate raw JS rejection oracle.
    return Promise.reject(mockFailure)
  }
  return Promise.resolve()
})
const mockUpdate = jest.fn((p: unknown) => {
  mockTrace.push(['update', p])
  if (mockReject === 'update') {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Deliberate raw JS rejection oracle.
    return Promise.reject(mockFailure)
  }
  return Promise.resolve()
})
const mockAdd = jest.fn((p: unknown) => {
  mockTrace.push(['add', p])
  if (mockReject === 'add') {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Deliberate raw JS rejection oracle.
    return Promise.reject(mockFailure)
  }
  return Promise.resolve()
})
const mockConfirm = jest.fn(() => {
  mockTrace.push(['haptic'])
  // oxlint-disable-next-line typescript/only-throw-error -- Preserve a raw JS throw before the original try.
  if (mockThrowConfirm) throw mockFailure
})
const mockMetric = jest.fn((name: string, value: unknown) => {
  mockTrace.push(['metric', name, value])
})
const mockShow = jest.fn((...args: unknown[]) => {
  mockTrace.push(['toast', ...args])
  if (mockThrowToast) {
    mockThrowToast = false
    // oxlint-disable-next-line typescript/only-throw-error -- Preserve a raw JS throw from the success handler.
    throw mockFailure
  }
})
const mockError = jest.fn((message: string, context: unknown) => {
  mockTrace.push(['log', message, context])
})
const mockHaptics = {confirm: mockConfirm}
const mockAnalytics = {metric: mockMetric}
const mockMuteControl = {open: jest.fn()}
const mockBlockControl = {open: jest.fn()}
let mockPromptCount = 0
const mockTrigger = jest.fn()
const mockTriggerProps = {
  accessibilityLabel: 'trigger',
  testID: 'menu-override',
  onPress: mockTrigger,
  disabled: false,
}
const mockCreator = {did: 'did:plc:a', handle: 'owner.test'}
const mockUri = 'at://did:plc:a/app.bsky.graph.list/list'
const mockBaseList = {
  uri: mockUri,
  creator: mockCreator,
  name: 'Named list',
  avatar: 'example.invalid/avatar',
  purpose: 'app.bsky.graph.defs#curatelist',
  description: 'description',
}
const mockExtra = Symbol('extra')
const mockConfig = {
  id: 'feed-id',
  type: 'list',
  value: mockUri,
  pinned: true,
  extra: {retain: true},
  [mockExtra]: 'symbol',
}

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/lib/routes/links', () => ({
  makeListLink: (handle: string, rkey: string) =>
    '/profile/' + handle + '/lists/' + rkey,
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, context: unknown) => mockError(message, context),
  },
}))
jest.mock('#/state/queries/listQueries', () => ({
  useListMuteMutation: () => ({
    mutateAsync: mockMute,
    isPending: mockPending === 'mute',
  }),
  useListBlockMutation: () => ({
    mutateAsync: mockBlock,
    isPending: mockPending === 'block',
  }),
}))
jest.mock('#/state/queries/preferences', () => ({
  useAddSavedFeedsMutation: () => ({
    mutateAsync: mockAdd,
    isPending: mockPending === 'add',
  }),
  useUpdateSavedFeedsMutation: () => ({
    mutateAsync: mockUpdate,
    isPending: mockPending === 'update',
  }),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockSelf ? {did: 'did:plc:a'} : null}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockShow(...args),
}))
jest.mock('#/view/com/profile/ProfileSubpageHeader', () => {
  const component = ({children, ...p}: HeaderViewProps) => {
    'use no memo'
    mockHeader(p)
    return <MockView>{children}</MockView>
  }
  return {ProfileSubpageHeader: component, make: component}
})
jest.mock('#/screens/ProfileList/components/MoreOptionsMenu', () => {
  const component = (p: {list: object}) => {
    'use no memo'
    mockMore(p)
    return <MockText>more</MockText>
  }
  return {MoreOptionsMenu: component, make: component}
})
jest.mock('#/components/RichText', () => ({
  RichText: (p: RichProps) => {
    mockRich(p)
    return <MockText>{p.value.text}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (p: ButtonProps) => {
    mockButtons(p)
    return <MockView testID={p.testID}>{p.children}</MockView>
  },
  ButtonIcon: () => <MockText>icon</MockText>,
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/icons/SvgIconPin', () => ({
  Pin_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMute', () => ({
  Mute_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  PersonX_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Menu', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Trigger: ({
    children,
  }: {
    children: (v: {props: typeof mockTriggerProps}) => ReactNode
  }) => <MockView>{children({props: mockTriggerProps})}</MockView>,
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Group: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Item: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  ItemIcon: () => <MockText>icon</MockText>,
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () =>
    mockPromptCount++ % 2 === 0 ? mockMuteControl : mockBlockControl,
  Basic: (p: PromptProps) => {
    mockPrompts(p)
    return <MockText>{p.title}</MockText>
  },
}))

beforeAll(() => i18n.load({en, de}))
beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockReject = undefined
  mockThrowConfirm = false
  mockThrowToast = false
  mockPending = undefined
  mockSelf = true
  mockPromptCount = 0
})

it.each([
  {
    locale: 'en',
    config: mockConfig,
    reject: undefined,
    throwConfirm: false,
    throwToast: false,
  },
  {
    locale: 'de',
    config: undefined,
    reject: undefined,
    throwConfirm: false,
    throwToast: false,
  },
  {
    locale: 'en',
    config: mockConfig,
    reject: 'update',
    throwConfirm: false,
    throwToast: false,
  },
  {
    locale: 'en',
    config: undefined,
    reject: 'add',
    throwConfirm: false,
    throwToast: false,
  },
  {
    locale: 'en',
    config: mockConfig,
    reject: undefined,
    throwConfirm: true,
    throwToast: false,
  },
  {
    locale: 'en',
    config: mockConfig,
    reject: undefined,
    throwConfirm: false,
    throwToast: true,
  },
])(
  'preserves pin haptic/spread/promise and raw error order ($locale $reject $throwConfirm $throwToast)',
  async ({locale, config, reject, throwConfirm, throwToast}) => {
    i18n.activate(locale)
    const list = mockBaseList as unknown as HeaderProps['list']
    const preferences = {
      savedFeeds: config ? [config] : [],
    } as unknown as HeaderProps['preferences']
    const run = async (Component: typeof Header) => {
      jest.clearAllMocks()
      mockTrace.length = 0
      mockReject = reject
      mockThrowConfirm = throwConfirm
      mockThrowToast = throwToast
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component rkey="list" list={list} preferences={preferences} />
        </I18nProvider>,
      )
      expect(mockHeader.mock.calls.at(-1)?.[0].creator).toBe(mockCreator)
      expect(mockHeader.mock.calls.at(-1)?.[0].href).toBe(
        '/profile/owner.test/lists/list',
      )
      expect(mockMore.mock.calls.at(-1)?.[0].list).toBe(list)
      expect(mockRich.mock.calls.at(-1)?.[0].value.text).toBe('description')
      const button = mockButtons.mock.calls.find(
        ([p]) => p.testID === (config ? 'unpinBtn' : 'pinBtn'),
      )?.[0]
      expect(button?.disabled).toBe(false)
      expect(button?.color).toBe(config ? 'secondary' : 'primary_subtle')
      if (throwConfirm) {
        await expect(button?.onPress?.()).rejects.toBe(mockFailure)
        expect(mockTrace).toEqual([['haptic']])
      } else {
        await button?.onPress?.()
        expect(mockTrace[0]).toEqual(['haptic'])
        if (config) {
          expect(mockUpdate).toHaveBeenCalledWith([{...config, pinned: false}])
          expect(mockAdd).not.toHaveBeenCalled()
        } else {
          expect(mockAdd).toHaveBeenCalledWith([
            {type: 'list', value: mockUri, pinned: true},
          ])
          expect(mockUpdate).not.toHaveBeenCalled()
        }
        expect(mockTrace.map(row => row[0])).toEqual(
          throwToast
            ? ['haptic', 'update', 'toast', 'toast', 'log']
            : reject
              ? ['haptic', config ? 'update' : 'add', 'toast', 'log']
              : ['haptic', config ? 'update' : 'add', 'toast'],
        )
        if (reject || throwToast) {
          expect(mockError).toHaveBeenCalledWith(
            'Failed to toggle pinned feed',
            {message: mockFailure},
          )
          expect(mockTrace.at(-1)?.[0]).toBe('log')
        } else {
          expect(mockError).not.toHaveBeenCalled()
        }
      }
      await tree.unmountAsync()
    }
    await run(Header)
  },
)

it.each([
  {block: true, failure: false},
  {block: false, failure: false},
  {block: true, failure: true},
  {block: false, failure: true},
])(
  'preserves moderation precedence and raw settlement ($block $failure)',
  async ({block, failure}) => {
    i18n.activate('en')
    const list = {
      ...mockBaseList,
      purpose: 'app.bsky.graph.defs#modlist',
      viewer: {blocked: block ? 'at://blocked' : undefined, muted: true},
    } as unknown as HeaderProps['list']
    const preferences = {
      savedFeeds: [],
    } as unknown as HeaderProps['preferences']
    const run = async (Component: typeof Header) => {
      jest.clearAllMocks()
      mockTrace.length = 0
      mockReject = failure ? (block ? 'block' : 'mute') : undefined
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component rkey="list" list={list} preferences={preferences} />
        </I18nProvider>,
      )
      const button = mockButtons.mock.calls.find(
        ([p]) => p.testID === (block ? 'unblockBtn' : 'unmuteBtn'),
      )?.[0]
      expect(button).toBeDefined()
      await button?.onPress?.()
      expect(mockTrace[0]).toEqual(
        block
          ? ['block', {uri: mockUri, block: false}]
          : ['mute', {uri: mockUri, mute: false}],
      )
      expect(mockTrace.map(row => row[0])).toEqual(
        failure
          ? [block ? 'block' : 'mute', 'toast']
          : [block ? 'block' : 'mute', 'toast', 'metric'],
      )
      expect(mockMetric).toHaveBeenCalledTimes(failure ? 0 : 1)
      if (!failure)
        expect(mockMetric).toHaveBeenCalledWith(
          'moderation:unsubscribedFromList',
          {listType: block ? 'block' : 'mute'},
        )
      await tree.unmountAsync()
    }
    await run(Header)
  },
)

it.each([false, true])(
  'preserves raw menu trigger spread, subscription prompts and result handling (failure=%s)',
  async failure => {
    i18n.activate(failure ? 'de' : 'en')
    const list = mockBaseList as unknown as HeaderProps['list']
    const run = async (Component: typeof SubscribeMenu) => {
      jest.clearAllMocks()
      mockPromptCount = 0
      mockTrace.length = 0
      mockPending = 'block'
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component list={list} />
        </I18nProvider>,
      )
      const trigger = mockButtons.mock.calls.find(
        ([p]) => p.testID === 'menu-override',
      )?.[0]
      expect(trigger?.onPress).toBe(mockTrigger)
      expect(trigger?.label).toBe('trigger')
      expect(trigger?.disabled).toBe(false) // raw render props override the pending prop
      const mute = mockPrompts.mock.calls.find(
        ([p]) => p.control === mockMuteControl,
      )?.[0]
      const block = mockPrompts.mock.calls.find(
        ([p]) => p.control === mockBlockControl,
      )?.[0]
      expect(block?.confirmButtonColor).toBe('negative')
      expect(mute?.confirmButtonColor).toBeUndefined()
      mockReject = failure ? 'mute' : undefined
      await mute?.onConfirm()
      mockReject = failure ? 'block' : undefined
      await block?.onConfirm()
      expect(mockMute).toHaveBeenCalledWith({uri: mockUri, mute: true})
      expect(mockBlock).toHaveBeenCalledWith({uri: mockUri, block: true})
      expect(mockTrace.map(row => row[0])).toEqual(
        failure
          ? ['mute', 'toast', 'block', 'toast']
          : ['mute', 'toast', 'metric', 'block', 'toast', 'metric'],
      )
      expect(mockMetric).toHaveBeenCalledTimes(failure ? 0 : 2)
      if (!failure)
        expect(mockMetric).toHaveBeenCalledWith('moderation:subscribedToList', {
          listType: 'block',
        })
      await tree.unmountAsync()
    }
    await run(SubscribeMenu)
  },
)
