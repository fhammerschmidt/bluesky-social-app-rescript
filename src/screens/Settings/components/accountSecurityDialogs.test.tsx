import {createElement, type ReactNode} from 'react'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {com} from '#/lexicons'
import {ChangePasswordDialog as PortPassword} from './ChangePasswordDialog'
import {DisableEmail2FADialog as Port2FA} from './DisableEmail2FADialog'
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
let mockAccount: unknown = {email: 'a@example.test'}
let mockRequest: () => Promise<unknown> = () => Promise.resolve()
let mockRefresh: () => Promise<unknown> = () => Promise.resolve()
let mockMobile = true,
  mockNative = true
const mockClient = {
  call: (...args: unknown[]) => {
    mockEvents.push(['call', ...args])
    return mockRequest()
  },
}
const mockLogout = (reason: unknown) => mockEvents.push(['logout', reason])
jest.mock('#/state/session', () => ({
  usePdsClient: () => mockClient,
  useSession: () => ({currentAccount: mockAccount}),
  useSessionApi: () => ({
    logoutCurrentAccount: mockLogout,
    refreshSession: () => {
      mockEvents.push('refresh')
      return mockRefresh()
    },
  }),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockEvents.push(['log', ...args])},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  IS_WEB: false,
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => ({atoms: {text: {color: '#000'}}}),
  useBreakpoints: () => ({gtMobile: mockMobile}),
  android: (s: unknown) => s,
  web: (s: unknown) => s,
}))
jest.mock('#/components/Typography', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Text, P: Text}
})
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: ({message}: {message: string}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        null,
        message,
      ),
}))
jest.mock('#/components/Dialog', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View} = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: (p: {
      children: ReactNode
      preventDismiss?: boolean
      nativeOptions?: import('react-native').StyleProp<
        import('react-native').ViewStyle
      >
    }) =>
      R.createElement(
        View,
        {
          testID: 'outer',
          accessibilityState: {busy: !!p.preventDismiss},
          style: p.nativeOptions,
        },
        p.children,
      ),
    Handle: () => null,
    ScrollableInner: View,
    Close: () => null,
    useDialogContext: () => mockControl,
  }
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Pressable, Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (p: {
      label: string
      disabled?: boolean
      onPress: () => void
      testID?: string
      children: ReactNode
    }) =>
      R.createElement(
        Pressable,
        {
          accessibilityRole: 'button',
          accessibilityLabel: p.label,
          testID: p.testID,
          onPress: p.onPress,
          disabled: p.disabled,
        },
        p.children,
      ),
    ButtonText: Text,
    ButtonIcon: () => null,
  }
})
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/forms/TextField', () => ({
  LabelText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/dialogs/EmailDialog/components/TokenField', () => ({
  TokenField: (p: {
    testID?: string
    value: string
    onChangeText: (v: string) => void
    onSubmitEditing?: () => void
    autoFocus?: boolean
    editable?: boolean
  }) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .TextInput,
        {...p, testID: p.testID ?? 'resetCode'},
      ),
}))
jest.mock('#/components/forms/PasswordField', () => {
  const PasswordField = (p: {
    label: string
    value: string
    onChangeText: (v: string) => void
  }) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .TextInput,
        {
          testID: 'newPassword',
          accessibilityLabel: p.label,
          value: p.value,
          onChangeText: p.onChangeText,
        },
      )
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
  mockAccount = {email: 'a@example.test'}
  mockRequest = () => Promise.resolve()
  mockRefresh = () => Promise.resolve()
  mockAfterClose = undefined
  mockMobile = true
  mockNative = true
}
beforeEach(init)
const control = mockControl as Parameters<typeof PortPassword>[0]['control']
function invalidToken(
  method:
    | typeof com.atproto.server.resetPassword
    | typeof com.atproto.server.updateEmail,
) {
  return new XrpcResponseError(
    method === com.atproto.server.resetPassword
      ? getMain(com.atproto.server.resetPassword)
      : getMain(com.atproto.server.updateEmail),
    new Response(JSON.stringify({error: 'InvalidToken'}), {status: 400}),
    {encoding: 'application/json', body: {error: 'InvalidToken'}},
  )
}
const errorOutcomes = [
  undefined,
  new Error('Network request failed'),
  new Error('Other'),
  invalidToken(com.atproto.server.resetPassword),
  invalidToken(com.atproto.server.updateEmail),
]
it('validates email before requesting a code with the typed SDK method', async () => {
  for (const local of [locales[0]])
    for (const email of [undefined, 'invalid', 'a@example.test'])
      for (const reason of [
        undefined,
        new Error('Network request failed'),
        new Error('Other'),
      ]) {
        async function run(Component: typeof PortPassword) {
          init()
          mockAccount = email === undefined ? undefined : {email}
          let finish!: () => void
          mockRequest = () =>
            new Promise((resolve, reject) => {
              finish = () => (reason ? reject(reason) : resolve(undefined))
            })
          const r = render(createElement(Component, {control}), {
            wrapper: wrapper(local),
          })
          fireEvent.press(r.getAllByRole('button')[0])

          if (finish)
            await act(async () => {
              finish()
              await Promise.resolve()
            })
          r.unmount()
        }
        await run(PortPassword)
        if (email === 'a@example.test')
          expect(mockEvents[0]).toEqual([
            'call',
            com.atproto.server.requestPasswordReset,
            {email},
          ])
        else expect(mockEvents).toEqual([])
      }
})
it('preserves reset validation, typed SDK request and logout only after success', async () => {
  for (const local of [locales[0]])
    for (const [token, password] of [
      ['bad', 'synthetic-password'],
      ['bad!', 'synthetic-password'],
      ['abcde23456', ''],
      ['abcde23456', 'short'],
      ['abcde23456', 'synthetic-password'],
    ])
      for (const reason of errorOutcomes) {
        async function run(Component: typeof PortPassword) {
          init()
          let finish!: () => void
          mockRequest = () =>
            new Promise((resolve, reject) => {
              finish = () => (reason ? reject(reason) : resolve(undefined))
            })
          const r = render(createElement(Component, {control}), {
            wrapper: wrapper(local),
          })
          fireEvent.press(r.getAllByRole('button')[1])
          fireEvent.changeText(r.getByTestId('resetCode'), token)
          fireEvent.changeText(r.getByTestId('newPassword'), password)
          fireEvent.press(r.getAllByRole('button')[0])

          if (finish)
            await act(async () => {
              finish()
              await Promise.resolve()
            })
          if (mockAfterClose) {
            expect(mockEvents).not.toContainEqual(['logout', 'Settings'])
            act(() => mockAfterClose?.())
          }
          r.unmount()
        }
        await run(PortPassword)
        if (
          (token === 'abcde23456' || token === 'bad') &&
          password === 'synthetic-password'
        ) {
          expect(mockEvents[0]).toEqual([
            'call',
            com.atproto.server.resetPassword,
            {token: token === 'bad' ? 'BAD' : 'ABCDE-23456', password},
          ])
          expect(mockEvents.includes('close')).toBe(!reason)
          expect(
            mockEvents.some(e => Array.isArray(e) && e[0] === 'logout'),
          ).toBe(!reason)
        } else expect(mockEvents).toEqual([])
      }
})
it('preserves native/web verification, formatted and fallback tokens, refresh and close ordering', async () => {
  for (const local of [locales[0]])
    for (const native of [true, false])
      for (const email of [undefined, 'a@example.test'])
        for (const code of ['abcde23456', ' hosted-token '])
          for (const outcome of [
            'success',
            'request-error',
            'refresh-error',
            'invalid-token',
            'wrong-method',
          ]) {
            async function run(Component: typeof Port2FA) {
              init()
              mockNative = native
              mockMobile = !native
              mockAccount = email === undefined ? undefined : {email}
              let finish!: () => void, finishRefresh!: () => void
              mockRequest = () =>
                new Promise((resolve, reject) => {
                  finish = () =>
                    outcome === 'request-error'
                      ? reject(new Error('Other'))
                      : outcome === 'invalid-token'
                        ? reject(invalidToken(com.atproto.server.updateEmail))
                        : outcome === 'wrong-method'
                          ? reject(
                              invalidToken(com.atproto.server.resetPassword),
                            )
                          : resolve(undefined)
                })
              mockRefresh = () =>
                new Promise((resolve, reject) => {
                  finishRefresh = () =>
                    outcome === 'refresh-error'
                      ? reject(new Error('Refresh failed'))
                      : resolve(undefined)
                })
              const r = render(createElement(Component, {control}), {
                wrapper: wrapper(local),
              })
              fireEvent.press(r.getByTestId('haveCodeButton'))
              fireEvent.changeText(r.getByTestId('confirmationCode'), code)
              fireEvent.press(r.getByTestId('confirmBtn'))

              if (finish)
                await act(async () => {
                  finish()
                  await Promise.resolve()
                })

              if (finishRefresh)
                await act(async () => {
                  finishRefresh()
                  await Promise.resolve()
                })
              r.unmount()
            }
            await run(Port2FA)
            if (email) {
              expect(mockEvents[0]).toEqual([
                'call',
                com.atproto.server.updateEmail,
                {
                  email,
                  token: code === 'abcde23456' ? 'ABCDE-23456' : 'hosted-token',
                  emailAuthFactor: false,
                },
              ])
              expect(mockEvents.includes('refresh')).toBe(
                outcome === 'success' || outcome === 'refresh-error',
              )
              expect(mockEvents.includes('close')).toBe(outcome === 'success')
            } else expect(mockEvents).toEqual(['close'])
          }
})
