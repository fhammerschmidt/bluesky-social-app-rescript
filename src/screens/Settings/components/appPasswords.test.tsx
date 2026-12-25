import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {
  act,
  fireEvent,
  render,
  renderHook,
  waitFor,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import * as Queries from '#/state/queries/appPasswordQueries'
import {com} from '#/lexicons'
import {AddAppPasswordDialog} from './AddAppPasswordDialog'
const mockEvents: unknown[] = []
const mockCreated = {
  name: 'Name',
  password: 'synthetic-fixture',
  createdAt: '2026-01-01T00:00:00Z',
  privileged: true,
}
const mockList = [{name: 'Name', createdAt: '2026-01-01T00:00:00Z'}]
let mockOutcome = 'success'
const mockFailure = new Error('Synthetic service failure')
const mockClient = {
  call: (method: unknown, params?: unknown) => {
    mockEvents.push([method, params])
    if (method === com.atproto.server.listAppPasswords)
      return Promise.resolve({passwords: mockList})
    if (mockOutcome === 'failure') return Promise.reject(mockFailure)
    if (method === com.atproto.server.createAppPassword)
      return Promise.resolve(mockCreated)
    return Promise.resolve(undefined)
  },
}
const mockControl = {
  id: 'dialog',
  ref: {current: null},
  open: () => {},
  close: () => mockEvents.push('close'),
}
let mockWeb = false
const mockFadeIn = {
    kind: 'fadeIn',
    delay: (ms: number) => ({kind: 'delay', ms}),
  },
  mockFadeOut = {kind: 'fadeOut'},
  mockSlideIn = {kind: 'slideIn'},
  mockSlideOut = {kind: 'slideOut'},
  mockLinear = {kind: 'linear'}
const mockTheme = {atoms: {text_contrast_medium: {color: '#333'}}}
jest.mock('#/state/session', () => ({usePdsClient: () => mockClient}))
jest.mock('#/state/queries', () => ({STALE: {MINUTES: {FIVE: 300000}}}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  native: (v: unknown) => (mockWeb ? undefined : v),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: () => null,
    Button: (p: {
      label: string
      children: ReactNode
      onPress: () => void
      disabled?: boolean
    }) =>
      R.createElement(
        Pressable,
        {
          accessibilityRole: 'button',
          accessibilityLabel: p.label,
          onPress: p.onPress,
          disabled: p.disabled,
        },
        p.children,
      ),
  }
})
jest.mock('#/components/Dialog', () => {
  const {View, TextInput} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: View,
    ScrollableInner: View,
    Handle: () => null,
    Close: () => null,
    Input: TextInput,
    useDialogContext: () => mockControl,
  }
})
jest.mock('#/components/forms/TextField', () => ({
  Root: jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/forms/Toggle', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Pressable, Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Item: (p: {
      label: string
      value: boolean
      onChange: (v: boolean) => void
      children: ReactNode
    }) =>
      R.createElement(
        Pressable,
        {
          accessibilityRole: 'checkbox',
          accessibilityLabel: p.label,
          onPress: () => p.onChange(!p.value),
        },
        p.children,
      ),
    Checkbox: () => null,
    LabelText: Text,
  }
})
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconSquareBehindSquare4', () => ({
  SquareBehindSquare4_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('./CopyButton', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {CopyButton: View}
})
jest.mock('#/screens/Settings/components/CopyButton', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {CopyButton: View}
})
jest.mock('react-native-reanimated', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: {View},
    LayoutAnimationConfig: View,
    get FadeIn() {
      return mockFadeIn
    },
    get FadeOut() {
      return mockFadeOut
    },
    get LinearTransition() {
      return mockLinear
    },
    get SlideInRight() {
      return mockSlideIn
    },
    get SlideOutLeft() {
      return mockSlideOut
    },
  }
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (client: QueryClient, local = locales[0]) =>
  function LocalWrapper({children}: {children: ReactNode}) {
    return (
      <QueryClientProvider client={client}>
        <I18nProvider i18n={local}>{children}</I18nProvider>
      </QueryClientProvider>
    )
  }
function normalize(value: unknown): unknown {
  if (value === com.atproto.server.createAppPassword) return 'create'
  if (value === com.atproto.server.listAppPasswords) return 'list'
  if (value === com.atproto.server.revokeAppPassword) return 'revoke'
  if (value instanceof Error) return {name: value.name, message: value.message}
  if (typeof value === 'function') return '[callback]'
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
it('matches actual query and mutation options, results and asynchronous cache invalidation', async () => {
  mockEvents.length = 0
  mockOutcome = 'success'
  const client = new QueryClient({
    defaultOptions: {queries: {retry: false}, mutations: {retry: false}},
  })
  const invalidate = jest
    .spyOn(client, 'invalidateQueries')
    .mockImplementation(() => new Promise(() => {}))
  const {result, unmount} = renderHook(
    () => ({
      q: Queries.useAppPasswordsQuery(),
      create: Queries.useAppPasswordCreateMutation(),
      revoke: Queries.useAppPasswordDeleteMutation(),
    }),
    {wrapper: wrapper(client)},
  )
  await waitFor(() => expect(result.current.q.data).toBe(mockList))
  expect(Queries.RQKEY()).toEqual(['app-passwords'])
  expect(Queries.RQKEY()).not.toBe(Queries.RQKEY())
  expect(
    client.getQueryCache().find({queryKey: Queries.RQKEY()})?.options,
  ).toMatchObject({staleTime: 300000})
  await act(async () => {
    expect(
      await result.current.create.mutateAsync({
        name: 'Name',
        privileged: true,
      }),
    ).toBe(mockCreated)
  })
  await act(async () => {
    expect(
      await result.current.revoke.mutateAsync({name: 'Name'}),
    ).toBeUndefined()
  })
  expect(invalidate.mock.calls).toEqual([
    [{queryKey: ['app-passwords']}],
    [{queryKey: ['app-passwords']}],
  ])
  expect(normalize(mockEvents)).toEqual([
    ['list', undefined],
    ['create', {name: 'Name', privileged: true}],
    ['revoke', {name: 'Name'}],
  ])
  unmount()
  client.clear()
})
it('preserves localized validation, actual mutation lifecycle and synthetic copy result', async () => {
  for (const local of locales)
    for (const web of [false, true])
      for (const scenario of [
        'short',
        'duplicate',
        'regex',
        'auto',
        'success',
        'failure',
      ]) {
        mockWeb = web
        mockOutcome = scenario === 'failure' ? 'failure' : 'success'
        mockEvents.length = 0
        const random = jest.spyOn(Math, 'random').mockReturnValue(13 / 31)
        const client = new QueryClient({
          defaultOptions: {
            queries: {retry: false},
            mutations: {retry: false},
          },
        })
        const r = render(
          createElement(AddAppPasswordDialog, {
            control: mockControl,
            passwords: ['Duplicate'],
          }),
          {wrapper: wrapper(client, local)},
        )
        const input = r.getByPlaceholderText('DeepSkyBlue')
        fireEvent.changeText(
          input,
          (
            {
              short: 'x',
              duplicate: 'Duplicate',
              regex: 'Invalid!',
              auto: '',
              success: ' Good Name ',
              failure: 'Good Name',
            } as const
          )[scenario],
        )
        fireEvent.press(r.getByRole('checkbox'))
        expect(r.getByRole('checkbox')).toBeTruthy()
        await act(async () => {
          fireEvent(input, 'submitEditing')
          await Promise.resolve()
        })
        await waitFor(() =>
          expect(
            client
              .getMutationCache()
              .getAll()
              .some(
                m => m.state.status === 'success' || m.state.status === 'error',
              ),
          ).toBe(true),
        )
        await act(async () => {
          await new Promise(resolve => setTimeout(resolve, 30))
        })
        const mutations = client.getMutationCache().getAll()
        const invalid = scenario === 'short' || scenario === 'duplicate'
        const failed = invalid || scenario === 'failure'
        expect(
          mutations.some(
            m => m.state.status === (failed ? 'error' : 'success'),
          ),
        ).toBe(true)
        if (invalid) {
          expect(mockEvents).toEqual([])
          const error = mutations.find(m => m.state.status === 'error')?.state
            .error
          expect(error).toBeInstanceOf(Error)
          expect((error as Error).name).toBe('DisplayableError')
        } else {
          expect(normalize(mockEvents)).toEqual([
            [
              'create',
              {
                name:
                  scenario === 'auto'
                    ? 'DeepSkyBlue'
                    : scenario === 'regex'
                      ? 'Invalid!'
                      : 'Good Name',
                privileged: true,
              },
            ],
          ])
          if (scenario === 'failure')
            expect(mutations.some(m => m.state.error === mockFailure)).toBe(
              true,
            )
          else expect(r.getByText('synthetic-fixture')).toBeTruthy()
        }
        r.unmount()
        client.clear()
        random.mockRestore()
      }
})
