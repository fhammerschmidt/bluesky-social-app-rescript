import {createElement, type ReactNode} from 'react'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {chat, com} from '#/lexicons'
import {DeactivateAccountDialog as PortDeactivate} from './DeactivateAccountDialog'
import {ExportCarDialog as PortExport} from './ExportCarDialog'
const mockEvents: unknown[] = []
const mockControl = {
  id: 'dialog',
  ref: {current: null},
  open: () => mockEvents.push('open'),
  close: (after?: () => void) => {
    mockEvents.push('close')
    after?.()
  },
}
let mockAccount: unknown = {did: 'did:plc:a'}
let mockRequest: () => Promise<unknown> = () => Promise.resolve()
let mockSave: (bytes: Uint8Array) => Promise<boolean> = () =>
  Promise.resolve(true)
const mockPds = {
  call: (...args: unknown[]) => {
    mockEvents.push(['pds', ...args])
    return mockRequest()
  },
}
const mockChat = {
  call: (...args: unknown[]) => {
    mockEvents.push(['chat', ...args])
    return mockRequest()
  },
}
const mockLogout = (reason: unknown) => mockEvents.push(['logout', reason])
const mockTheme = {
  palette: {negative_400: '#d00'},
  atoms: {
    text_contrast_medium: {color: '#333'},
    text_contrast_high: {color: '#000'},
    bg_contrast_25: {backgroundColor: '#ddd'},
  },
}
let mockDeactivatePress: () => Promise<void>
jest.mock('#/state/session', () => ({
  usePdsClient: () => mockPds,
  useChatClient: () => mockChat,
  useSession: () => ({currentAccount: mockAccount}),
  useSessionApi: () => ({logoutCurrentAccount: mockLogout}),
}))
jest.mock('#/lib/media/manip', () => ({
  saveBytesToDisk: (file: string, bytes: Uint8Array, mime: string) => {
    mockEvents.push(['save', file, bytes, mime])
    return mockSave(bytes)
  },
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockEvents.push(['log', ...args])},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  web: (s: unknown) => s,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Divider', () => ({Divider: () => null}))
jest.mock('#/components/Prompt', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: View,
    TitleText: Text,
    DescriptionText: Text,
    Actions: View,
    Cancel: () => null,
  }
})
jest.mock('#/components/Dialog', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: View,
    Handle: () => null,
    ScrollableInner: View,
    Close: () => null,
  }
})
jest.mock('#/components/Link', () => ({
  InlineLinkText: (p: {label: string; to: string; children: ReactNode}) => {
    const R = jest.requireActual<typeof import('react')>('react'),
      {Text} = jest.requireActual<typeof import('react-native')>('react-native')
    return R.createElement(
      Text,
      {accessibilityLabel: p.label, testID: p.to},
      p.children,
    )
  },
}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconDownload', () => ({
  Download_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Pressable, Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (p: {
      color: string
      label: string
      disabled?: boolean
      onPress: () => Promise<void>
      children: ReactNode
    }) => {
      if (p.color === 'negative') mockDeactivatePress = p.onPress
      return R.createElement(
        Pressable,
        {
          accessibilityLabel: p.label,
          accessibilityRole: 'button',
          disabled: p.disabled,
          onPress: p.onPress,
          testID: p.color === 'negative' ? 'deactivate' : undefined,
        },
        p.children,
      )
    },
    ButtonText: Text,
    ButtonIcon: () => null,
  }
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocalWrapper({children}: {children: ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
function normalize(value: unknown): unknown {
  if (value instanceof Error) return {message: value.message}
  if (typeof value === 'function') return '[callback]'
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(value).map(k => [k, normalize(Reflect.get(value, k))]),
    )
  return value
}
function init() {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockEvents.length = 0
  mockAccount = {did: 'did:plc:a'}
  mockRequest = () => Promise.resolve()
  mockSave = () => Promise.resolve(true)
}
beforeEach(init)
const control = mockControl as Parameters<typeof PortExport>[0]['control']
it('preserves account deactivation success, bad-scope/raw rejection and logout order with mocked client', async () => {
  for (const local of locales)
    for (const reason of [
      'success',
      new Error('Bad token scope'),
      new Error('Other'),
      Symbol('raw'),
      undefined,
      null,
    ]) {
      async function run(Component: typeof PortDeactivate) {
        init()
        let settle!: () => void
        mockRequest = () =>
          new Promise((resolve, reject) => {
            settle = () =>
              // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejection
              reason === 'success' ? resolve(undefined) : reject(reason)
          })
        const r = render(createElement(Component, {control}), {
          wrapper: wrapper(local),
        })
        let pending!: Promise<void>
        act(() => {
          pending = mockDeactivatePress()
        })
        const pendingTree = normalize(r.toJSON())
        let thrown: unknown
        await act(async () => {
          settle()
          try {
            await pending
          } catch (error) {
            thrown = error
          }
        })
        const result = {
          pendingTree,
          tree: normalize(r.toJSON()),
          events: normalize(mockEvents),
          thrown: normalize(thrown),
        }
        expect(mockEvents[0]).toEqual([
          'pds',
          com.atproto.server.deactivateAccount,
          {},
        ])
        if (reason === 'success') {
          expect(mockEvents).toContain('close')
          expect(mockEvents).toContainEqual(['logout', 'Deactivated'])
        } else if (reason !== undefined && reason !== null) {
          expect(
            mockEvents.some(
              e => Array.isArray(e) && e[0] === 'log' && e[1] === reason,
            ),
          ).toBe(true)
        }
        r.unmount()
        return result
      }
      const result = await run(PortDeactivate)
      expect(mockEvents.includes('close')).toBe(reason === 'success')
      expect(mockEvents.some(e => Array.isArray(e) && e[0] === 'logout')).toBe(
        reason === 'success',
      )
      if (reason === null || reason === undefined)
        expect(result.thrown).toBeDefined()
    }
})
it('passes the exact bytes and file/MIME arguments to a mocked saver and handles cancel/failure', async () => {
  const bytes = new Uint8Array([0, 255, 42])
  for (const local of locales)
    for (const kind of ['repo', 'chat'])
      for (const account of [undefined, {did: 'did:plc:a'}])
        for (const outcome of [
          'save',
          'cancel',
          'request-error',
          'save-error',
        ]) {
          async function run(Component: typeof PortExport) {
            init()
            mockAccount = account
            let resolveRequest!: () => void, resolveSave!: () => void
            const raw = {message: 'private mock rejection'}
            mockRequest = () =>
              new Promise((resolve, reject) => {
                resolveRequest = () =>
                  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejection
                  outcome === 'request-error' ? reject(raw) : resolve(bytes)
              })
            mockSave = received => {
              expect(received).toBe(bytes)
              return new Promise((resolve, reject) => {
                resolveSave = () =>
                  outcome === 'save-error'
                    ? // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejection
                      reject(raw)
                    : resolve(outcome === 'save')
              })
            }
            const r = render(createElement(Component, {control}), {
              wrapper: wrapper(local),
            })
            const buttons = r.getAllByRole('button')
            fireEvent.press(buttons[kind === 'repo' ? 0 : 1])
            const pending = normalize(r.toJSON())
            if (account)
              await act(async () => {
                resolveRequest()
                await Promise.resolve()
              })
            if (resolveSave)
              await act(async () => {
                resolveSave()
                await Promise.resolve()
              })
            if (account) {
              expect(mockEvents[0]).toEqual(
                kind === 'repo'
                  ? ['pds', com.atproto.sync.getRepo, {did: 'did:plc:a'}]
                  : ['chat', chat.bsky.actor.exportAccountData],
              )
              if (outcome !== 'request-error')
                expect(mockEvents[1]).toEqual([
                  'save',
                  kind === 'repo' ? 'repo.car' : 'chat.jsonl',
                  bytes,
                  kind === 'repo'
                    ? 'application/vnd.ipld.car'
                    : 'application/jsonl',
                ])
              if (outcome.endsWith('error'))
                expect(
                  mockEvents.some(
                    e =>
                      Array.isArray(e) &&
                      e[0] === 'log' &&
                      (e[2] as {message: unknown}).message === raw,
                  ),
                ).toBe(true)
            } else expect(mockEvents).toEqual([])
            const result = {
              pending,
              tree: normalize(r.toJSON()),
              events: normalize(mockEvents),
            }
            r.unmount()
            return result
          }
          await run(PortExport)
          expect(
            mockEvents.some(e => Array.isArray(e) && e[0] === 'toast'),
          ).toBe(Boolean(account) && outcome !== 'cancel')
        }
})
