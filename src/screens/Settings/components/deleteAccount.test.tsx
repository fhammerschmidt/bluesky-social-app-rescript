import {createElement, type ReactNode} from 'react'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {chat, com} from '#/lexicons'
import {createAwaitFinallyGuard} from '../../../../packages/bindings/src/NativeControlNative'
import {DeleteAccountDialog as Port} from './DeleteAccountDialog'
const mockEvents: unknown[] = []
let mockAfterClose: (() => void) | undefined
const mockControl = {
  id: 'dialog',
  ref: {current: null},
  open: () => mockEvents.push('open'),
  close: (after?: () => void) => {
    mockEvents.push('close')
    mockAfterClose = after
  },
}
const mockDeactivateControl = {
  ...mockControl,
  open: () => mockEvents.push('deactivate'),
}
const account = {did: 'did:plc:a', handle: 'a.test', email: 'a@example.test'}
let mockAccount: unknown = account
let mockPdsRequest: (...args: unknown[]) => Promise<unknown> = () =>
  Promise.resolve()
let mockChatRequest: () => Promise<unknown> = () => Promise.resolve()
const mockClient = {
  call: (...args: unknown[]) => {
    mockEvents.push(['pds', ...args])
    return mockPdsRequest(...args)
  },
}
const mockChat = {
  call: (...args: unknown[]) => {
    mockEvents.push(['chat', ...args])
    return mockChatRequest()
  },
}
const mockRemove = (value: unknown) => mockEvents.push(['remove', value])
const mockTheme = {
  atoms: {text: {color: '#000'}, text_contrast_medium: {color: '#333'}},
}
jest.mock('#/state/session', () => ({
  usePdsClient: () => mockClient,
  useChatClient: () => mockChat,
  useSession: () => ({currentAccount: mockAccount}),
  useSessionApi: () => ({removeAccount: mockRemove}),
}))
jest.mock('#/Navigation', () => ({
  resetToTab: (tab: string) => mockEvents.push(['reset', tab]),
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
}))
jest.mock('#/components/Typography', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Text, Span: Text}
})
jest.mock('#/components/Admonition', () => ({
  Admonition:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/icons/SvgIconEnvelope', () => ({
  Envelope_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Prompt', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: View,
    Content: View,
    TitleText: Text,
    DescriptionText: Text,
    Actions: View,
    Cancel: () => null,
    Action: (p: {
      cta: string
      disabled?: boolean
      onPress: () => void
      shouldCloseOnPress: boolean
    }) =>
      R.createElement(
        Pressable,
        {
          accessibilityRole: 'button',
          accessibilityLabel: p.cta,
          onPress: p.onPress,
          disabled: p.disabled,
        },
        R.createElement(Text, null, p.cta),
      ),
  }
})
jest.mock('#/components/Link', () => ({
  createStaticClick: (callback: () => void) => ({onPress: callback}),
  SimpleInlineLinkText: (p: {
    label: string
    children: ReactNode
    onPress?: () => void
  }) =>
    jest.requireActual<typeof import('react')>('react').createElement(
      jest.requireActual<typeof import('react-native')>('react-native').Text,
      {
        accessibilityLabel: p.label,
        onPress: p.onPress,
        testID: p.onPress ? 'static-link' : undefined,
      },
      p.children,
    ),
}))
jest.mock('#/components/forms/TextField', () => ({
  LabelText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/dialogs/EmailDialog/components/TokenField', () => ({
  isValidCode: (token: string) => Boolean(token && /^[a-z0-9]+$/i.test(token)),
  TokenField: (p: {
    value: string
    onChangeText: (v: string) => void
    onSubmitEditing: () => void
  }) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .TextInput,
        {...p, testID: 'confirmCode'},
      ),
}))
jest.mock('#/components/forms/PasswordField', () => {
  const PasswordField = (p: {
    inputRef: {current: unknown}
    testID: string
    label: string
    value: string
    onChangeText: (v: string) => void
    onSubmitEditing: () => void
  }) => {
    p.inputRef.current = {focus: () => mockEvents.push('focus')}
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .TextInput,
        {
          testID: p.testID,
          accessibilityLabel: p.label,
          value: p.value,
          onChangeText: p.onChangeText,
          onSubmitEditing: p.onSubmitEditing,
        },
      )
  }
  return {PasswordField, make: PasswordField}
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocalWrapper({children}: {children: ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
function init() {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockEvents.length = 0
  mockAccount = account
  mockPdsRequest = () => Promise.resolve()
  mockChatRequest = () => Promise.resolve()
  mockAfterClose = undefined
}
beforeEach(init)
type Props = Parameters<typeof Port>[0]
const control = mockControl as Props['control'],
  deactivateDialogControl =
    mockDeactivateControl as Props['deactivateDialogControl']
it('preserves localized send/resend, pending guard, focus and deactivation handoff with mocked client', async () => {
  for (const local of locales)
    for (const reason of [
      undefined,
      new Error('Bad token scope'),
      new Error('Network request failed'),
      'server-error',
    ]) {
      async function run(Component: typeof Port) {
        init()
        let finish!: () => void
        mockPdsRequest = () =>
          new Promise((resolve, reject) => {
            // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify original arbitrary native rejection
            finish = () => (reason ? reject(reason) : resolve(undefined))
          })
        const r = render(
          createElement(Component, {control, deactivateDialogControl}),
          {wrapper: wrapper(local)},
        )
        const first = r.getAllByRole('button')[0]
        fireEvent.press(first)
        fireEvent.press(r.getAllByRole('button')[0])
        expect(
          mockEvents.filter(e => Array.isArray(e) && e[0] === 'pds'),
        ).toHaveLength(1)
        await act(async () => {
          finish()
          await Promise.resolve()
        })

        if (!reason) {
          fireEvent.changeText(r.getByTestId('confirmCode'), 'abcde23456')
          fireEvent(r.getByTestId('confirmCode'), 'submitEditing')
          expect(mockEvents).toContain('focus')
          fireEvent.press(r.getByTestId('static-link'))
          await act(async () => {
            finish()
            await Promise.resolve()
          })
          expect(
            mockEvents.filter(e => Array.isArray(e) && e[0] === 'pds'),
          ).toHaveLength(2)
          if (local.locale === 'en')
            expect(r.getByText('Email sent!', {exact: false})).toBeTruthy()
        }
        if (reason) {
          fireEvent.press(r.getByTestId('static-link'))
          expect(mockAfterClose).toBeDefined()
          act(() => mockAfterClose?.())
          expect(mockEvents).toContain('deactivate')
        }
        r.unmount()
      }
      await run(Port)
      expect(mockEvents.includes('deactivate')).toBe(Boolean(reason))
      expect(mockEvents.includes('focus')).toBe(!reason)
    }
})
it('preserves two-step confirmation, ordered mocked requests and deferred account identity', async () => {
  for (const local of locales)
    for (const outcome of [
      'success',
      'chat-error',
      'pds-error',
      'missing-account',
    ]) {
      async function run(Component: typeof Port) {
        init()
        if (outcome === 'missing-account') mockAccount = undefined
        let finishChat!: () => void, finishPds!: () => void
        mockChatRequest = () =>
          new Promise((resolve, reject) => {
            finishChat = () =>
              outcome === 'chat-error'
                ? reject(new Error('chat failure'))
                : resolve(undefined)
          })
        mockPdsRequest = method =>
          method === com.atproto.server.requestAccountDelete
            ? Promise.resolve()
            : new Promise((resolve, reject) => {
                finishPds = () =>
                  outcome === 'pds-error'
                    ? // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify original arbitrary native rejection
                      reject('pds failure')
                    : resolve(undefined)
              })
        const r = render(
          createElement(Component, {control, deactivateDialogControl}),
          {wrapper: wrapper(local)},
        )
        await act(async () => {
          fireEvent.press(r.getAllByRole('button')[0])
          await Promise.resolve()
        })
        fireEvent.changeText(r.getByTestId('confirmCode'), 'abcde23456')
        fireEvent.changeText(
          r.getByTestId('newPasswordInput'),
          'synthetic-password',
        )
        fireEvent.press(r.getAllByRole('button')[0])

        fireEvent.press(r.getAllByRole('button')[0])
        if (finishChat)
          await act(async () => {
            finishChat()
            await Promise.resolve()
          })
        if (finishPds)
          await act(async () => {
            finishPds()
            await Promise.resolve()
          })
        if (mockAfterClose) {
          expect(mockEvents).not.toContainEqual(['remove', account])
          act(() => mockAfterClose?.())
          expect(
            mockEvents.find(e => Array.isArray(e) && e[0] === 'remove'),
          ).toEqual(['remove', account])
          const removed = mockEvents.find(
            e => Array.isArray(e) && e[0] === 'remove',
          ) as unknown[]
          expect(removed[1]).toBe(account)
        }
        r.unmount()
      }
      await run(Port)
      expect(
        mockEvents.filter(e => Array.isArray(e) && e[0] === 'chat'),
      ).toHaveLength(outcome === 'missing-account' ? 0 : 1)
      expect(
        mockEvents.filter(
          e =>
            Array.isArray(e) &&
            e[0] === 'pds' &&
            e[1] === com.atproto.server.deleteAccount,
        ),
      ).toHaveLength(outcome === 'success' || outcome === 'pds-error' ? 1 : 0)
      if (outcome !== 'missing-account')
        expect(mockEvents).toContainEqual([
          'chat',
          chat.bsky.actor.deleteAccount,
        ])
      if (outcome === 'success' || outcome === 'pds-error')
        expect(mockEvents).toContainEqual([
          'pds',
          com.atproto.server.deleteAccount,
          {
            did: account.did,
            password: 'synthetic-password',
            token: 'ABCDE-23456',
          },
        ])
      expect(mockEvents.some(e => Array.isArray(e) && e[0] === 'remove')).toBe(
        outcome === 'success',
      )
    }
})

it('runs native finally after a throwing success callback and preserves raw rejection on the same await turn', async () => {
  const reason = Symbol('raw'),
    events: unknown[] = []
  const run = createAwaitFinallyGuard(
    () => {
      events.push('before')
    },
    () => {
      events.push('run')
      return Promise.resolve(7)
    },
    e => {
      events.push(e)
    },
    () => {
      events.push('finally')
    },
    value => {
      events.push(value)
      // oxlint-disable-next-line typescript/only-throw-error -- verify original arbitrary thrown reason
      throw reason
    },
  )
  const pending = run()
  expect(events).toEqual(['before', 'run'])
  await Promise.resolve()
  expect(events).toEqual(['before', 'run', 7, reason, 'finally'])
  await pending
})
