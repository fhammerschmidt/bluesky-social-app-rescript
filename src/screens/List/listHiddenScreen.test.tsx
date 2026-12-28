import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ListHiddenScreen} from './ListHiddenScreen'

type Props = Parameters<typeof ListHiddenScreen>[0]
type ButtonProps = PropsWithChildren<{
  label: string
  disabled: boolean
  onPress: () => unknown
  color: string
}>
type Viewer = {muted?: boolean; blocked?: string}
type Deferred = {
  promise: Promise<void>
  resolve: () => void
  reject: (error: unknown) => void
}

const mockTrace: unknown[][] = []
const mockButtons = jest.fn((_p: ButtonProps) => {})
const mockFailure = {raw: 'test failure'}
let mockOwner = false
let mockWide = false
let mockMuteDeferred: Deferred | undefined
let mockBlockDeferred: Deferred | undefined
let mockRemoveDeferred: Deferred | undefined
const deferred = (): Deferred => {
  let resolve!: () => void
  let reject!: (e: unknown) => void
  const promise = new Promise<void>((ok, fail) => {
    resolve = ok
    reject = fail
  })
  return {promise, resolve, reject}
}
const mockMute = jest.fn((p: unknown) => {
  mockTrace.push(['mute', p])
  return mockMuteDeferred?.promise ?? Promise.resolve()
})
const mockBlock = jest.fn((p: unknown) => {
  mockTrace.push(['block', p])
  return mockBlockDeferred?.promise ?? Promise.resolve()
})
const mockRemove = jest.fn((p: unknown) => {
  mockTrace.push(['remove', p])
  return mockRemoveDeferred?.promise ?? Promise.resolve()
})
const mockInvalidate = jest.fn((p: unknown) => {
  mockTrace.push(['invalidate', p])
  return new Promise<void>(() => {})
})
const mockQuery = {invalidateQueries: mockInvalidate}
const mockVisible = jest.fn((visible: boolean) => {
  mockTrace.push(['visible', visible])
})
const mockGoBack = jest.fn(() => {
  mockTrace.push(['back'])
})
const mockLog = jest.fn((message: string, context: unknown) =>
  mockTrace.push(['log', message, context]),
)
const mockToast = jest.fn((...args: unknown[]) =>
  mockTrace.push(['toast', ...args]),
)
const mockUri = 'at://did:plc:a/app.bsky.graph.list/list'
const mockCreator = {did: 'did:plc:a', handle: 'owner.test'}
const mockBaseList = {
  uri: mockUri,
  creator: mockCreator,
  name: 'Named list',
  purpose: 'app.bsky.graph.defs#modlist',
}
const mockConfig = {
  id: 'feed-id',
  type: 'list',
  value: mockUri,
  pinned: true,
  extra: {retain: true},
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useBreakpoints: () => ({gtMobile: mockWide}),
  useTheme: () => ({
    atoms: {
      border_contrast_low: {borderColor: 'low'},
      text_contrast_high: {color: 'high'},
      text_contrast_medium: {color: 'medium'},
    },
  }),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockOwner ? {did: 'did:plc:a'} : null}),
}))
jest.mock('#/state/queries/listQueries', () => ({
  RQKEY_ROOT: 'list',
  useListBlockMutation: () => ({mutateAsync: mockBlock}),
  useListMuteMutation: () => ({mutateAsync: mockMute}),
}))
jest.mock('#/state/queries/preferences', () => ({
  useRemoveFeedMutation: () => ({mutateAsync: mockRemove}),
}))
jest.mock('#/lib/hooks/useGoBack', () => ({useGoBack: () => mockGoBack}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQuery}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, context: unknown) => mockLog(message, context),
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/moderation/Hider', () => ({
  useHider: () => ({setIsContentVisible: mockVisible}),
}))
jest.mock('#/view/com/util/Views', () => {
  const centeredView = (p: PropsWithChildren) => <MockView {...p} />
  return {CenteredView: centeredView, Centered$make: centeredView}
})
jest.mock('#/components/Typography', () => ({
  Text: (p: PropsWithChildren) => <MockText {...p} />,
}))
jest.mock('#/components/Button', () => ({
  Button: (p: ButtonProps) => {
    mockButtons(p)
    return (
      <MockView
        accessibilityLabel={p.label}
        accessibilityHint=""
        accessibilityState={{disabled: p.disabled}}>
        {p.children}
      </MockView>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => <MockText>loader</MockText>,
}))
jest.mock('#/components/icons/SvgIconEyeSlash', () => ({
  EyeSlash_Stroke2_Corner0_Rounded: () => <MockText>eye</MockText>,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))

beforeAll(() => i18n.load({en, de}))
beforeEach(() => {
  i18n.activate('en')
  mockOwner = false
  mockWide = false
  mockMuteDeferred = undefined
  mockBlockDeferred = undefined
  mockRemoveDeferred = undefined
  jest.clearAllMocks()
  mockTrace.length = 0
})

const getButton = (label: string) =>
  mockButtons.mock.calls.filter(([p]) => p.label === label).at(-1)?.[0]
const flush = async () => {
  for (let i = 0; i < 6; i++) await Promise.resolve()
}
const render = (Screen: typeof ListHiddenScreen, props: Props) =>
  renderAsync(
    <I18nProvider i18n={i18n}>
      <Screen {...props} />
    </I18nProvider>,
  )
const makeProps = (list: object, config = false): Props => ({
  list: list as Props['list'],
  preferences: {
    savedFeeds: config ? [mockConfig] : [],
  } as unknown as Props['preferences'],
})

it.each([
  {owner: true, wide: true, viewer: undefined, locale: 'en'},
  {owner: false, wide: false, viewer: {blockedBy: true}, locale: 'en'},
  {owner: false, wide: true, viewer: undefined, locale: 'de'},
])(
  'preserves creator moderation, rich translated description, owner override and back ($owner $viewer $locale)',
  async ({owner, wide, viewer, locale}) => {
    i18n.activate(locale)
    mockOwner = owner
    mockWide = wide
    const props = makeProps(
      {...mockBaseList, creator: {...mockCreator, viewer}},
      true,
    )
    const run = async (Screen: typeof ListHiddenScreen) => {
      jest.clearAllMocks()
      mockTrace.length = 0
      const tree = await render(Screen, props)
      if (owner) {
        getButton('Show list anyway')?.onPress()
        expect(mockVisible).toHaveBeenCalledWith(true)
      } else {
        expect(getButton('Show list anyway')).toBeUndefined()
        if (locale === 'en')
          expect(tree.getByText('Creator has been blocked')).toBeTruthy()
        else expect(JSON.stringify(tree.toJSON())).toContain('@owner.test')
      }
      const back = mockButtons.mock.calls.find(
        ([p]) => p.color === 'primary',
      )?.[0]
      expect(back?.onPress).toBe(mockGoBack)
      back?.onPress()
      expect(mockGoBack).toHaveBeenCalledTimes(1)
      await tree.unmountAsync()
    }
    await run(ListHiddenScreen)
  },
)

it.each([
  'success',
  'unmute-error',
  'unblock-error',
  'changed-viewer',
] as const)(
  'preserves sequential mute/block, processing state and raw rejection (%s)',
  async mode => {
    const run = async (Screen: typeof ListHiddenScreen) => {
      jest.clearAllMocks()
      mockTrace.length = 0
      const viewer: Viewer = {
        muted: true,
        blocked: mode === 'changed-viewer' ? undefined : 'at://blocked',
      }
      const props = makeProps({...mockBaseList, viewer})
      const mute = deferred()
      const block = deferred()
      mockMuteDeferred = mute
      mockBlockDeferred = block
      const tree = await render(Screen, props)
      const unsubscribe = getButton('Unsubscribe from list')
      expect(unsubscribe?.disabled).toBe(false)
      await act(async () => {
        expect(unsubscribe?.onPress()).toBeUndefined()
        await flush()
      })
      expect(mockMute).toHaveBeenCalledWith({uri: mockUri, mute: false})
      expect(mockBlock).not.toHaveBeenCalled()
      expect(getButton('Unsubscribe from list')?.disabled).toBe(true)
      if (mode === 'changed-viewer') viewer.blocked = 'at://new-block'
      await act(async () => {
        if (mode === 'unmute-error') mute.reject(mockFailure)
        else mute.resolve()
        await flush()
      })
      if (mode === 'unmute-error') {
        expect(mockBlock).not.toHaveBeenCalled()
        expect(mockLog).toHaveBeenCalledWith('Failed to unmute list', {
          message: mockFailure,
        })
      } else {
        expect(mockBlock).toHaveBeenCalledWith({uri: mockUri, block: false})
        expect(getButton('Unsubscribe from list')?.disabled).toBe(true)
        await act(async () => {
          if (mode === 'unblock-error') block.reject(mockFailure)
          else block.resolve()
          await flush()
        })
        if (mode === 'unblock-error')
          expect(mockLog).toHaveBeenCalledWith('Failed to unblock list', {
            message: mockFailure,
          })
      }
      expect(getButton('Unsubscribe from list')?.disabled).toBe(false)
      if (mode.endsWith('error')) {
        expect(mockInvalidate).not.toHaveBeenCalled()
        expect(mockTrace.at(-1)?.[0]).toBe('toast')
      } else {
        expect(mockInvalidate).toHaveBeenCalledWith({queryKey: ['list']})
        expect(mockToast).toHaveBeenCalledWith('Unsubscribed from list')
        expect(mockTrace.map(row => row[0])).toEqual([
          'mute',
          'block',
          'invalidate',
          'toast',
        ])
      }
      await tree.unmountAsync()
    }
    await run(ListHiddenScreen)
  },
)

it.each([
  {curate: false, config: true, failure: false},
  {curate: true, config: true, failure: true},
  {curate: true, config: false, failure: false},
])(
  'preserves saved-feed removal, void wrapper and processing semantics ($curate $config $failure)',
  async ({curate, config, failure}) => {
    const props = makeProps(
      {
        ...mockBaseList,
        purpose: curate
          ? 'app.bsky.graph.defs#curatelist'
          : 'app.bsky.graph.defs#modlist',
        viewer: {muted: true},
      },
      config,
    )
    const run = async (Screen: typeof ListHiddenScreen) => {
      jest.clearAllMocks()
      mockTrace.length = 0
      const remove = deferred()
      mockRemoveDeferred = remove
      const tree = await render(Screen, props)
      const btn = getButton(
        curate ? 'Unsubscribe from list' : 'Remove from saved feeds',
      )
      expect(btn?.disabled).toBe(false)
      let promise: unknown
      await act(async () => {
        promise = btn?.onPress()
        await flush()
      })
      if (curate) expect(promise).toBeUndefined()
      expect(
        getButton(curate ? 'Unsubscribe from list' : 'Remove from saved feeds')
          ?.disabled,
      ).toBe(false)
      if (config) {
        expect(mockRemove.mock.calls[0][0]).toBe(mockConfig)
        await act(async () => {
          if (failure) remove.reject(mockFailure)
          else remove.resolve()
          await Promise.resolve(promise)
          await flush()
        })
        if (failure)
          expect(mockLog).toHaveBeenCalledWith(
            'Failed to remove list from saved feeds',
            {message: mockFailure},
          )
        else expect(mockToast).toHaveBeenCalledWith('Removed from saved feeds')
      } else expect(mockRemove).not.toHaveBeenCalled()
      expect(mockMute).not.toHaveBeenCalled()
      expect(mockBlock).not.toHaveBeenCalled()
      await tree.unmountAsync()
    }
    await run(ListHiddenScreen)
  },
)
