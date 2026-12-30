import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {ChangeHandleDialog} from './ChangeHandleDialog'
const mockEvents: unknown[] = []
const mockControl = {
  id: 'dialog',
  ref: {current: null},
  open: () => {},
  close: () => mockEvents.push('close'),
}
const mockAccount = {
  did: 'did:plc:a',
  handle: 'a.bsky.social',
  service: 'https://example.test',
}
let mockService: unknown = {availableUserDomains: ['.bsky.social']}
let mockServiceError: unknown
let mockUpdateError: unknown
let mockDid = 'did:plc:a'
let mockVerified = false
let mockWeb = false
let mockGtMobile = false
let mockOnSegmentChange: (value: string) => void = () => {}
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#333'},
    bg_contrast_25: {backgroundColor: '#eee'},
    border_contrast_low: {borderColor: '#aaa'},
  },
  palette: {white: '#fff', positive_500: '#0a0'},
}
const mockAnimations = {
  FadeIn: {kind: 'fadeIn'},
  FadeOut: {kind: 'fadeOut'},
  LinearTransition: {kind: 'linear'},
  SlideInLeft: {kind: 'in-left'},
  SlideInRight: {kind: 'in-right'},
  SlideOutLeft: {kind: 'out-left'},
  SlideOutRight: {kind: 'out-right'},
}
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  useSessionApi: () => ({
    refreshSession: () => {
      mockEvents.push('refresh')
      return Promise.resolve()
    },
  }),
}))
jest.mock('#/state/queries/service', () => ({
  useServiceQuery: (url: string) => {
    mockEvents.push(['service', url])
    return {
      data: mockService,
      error: mockServiceError,
      refetch: () => {
        mockEvents.push('refetch')
        return Promise.resolve()
      },
    }
  },
}))
jest.mock('#/state/queries/profile', () => ({
  RQKEY: (did: string) => ['profile', did],
}))
jest.mock('#/state/queries/useCurrentAccountProfile', () => ({
  useCurrentAccountProfile: () => undefined,
}))
jest.mock('#/components/verification/verificationState', () => ({
  useSimpleVerificationState: () => ({
    isVerified: mockVerified,
    role: 'default',
  }),
}))
jest.mock('#/state/queries/handleQueries', () => ({
  useFetchDid: () => (domain: string) => {
    mockEvents.push(['resolve', domain])
    return Promise.resolve(mockDid)
  },
  useUpdateHandleMutation: (options: {onSuccess: (value: string) => void}) =>
    jest
      .requireActual<typeof import('@tanstack/react-query')>(
        '@tanstack/react-query',
      )
      .useMutation({
        mutationFn: ({handle}: {handle: string}) => {
          mockEvents.push(['update', handle])
          if (mockUpdateError) {
            // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- test raw rejection parity
            return Promise.reject(mockUpdateError)
          }
          return Promise.resolve()
        },
        onSuccess: (_, vars) => options.onSuccess(vars.handle),
      }),
}))
jest.mock('#/lib/constants', () => ({
  HITSLOP_10: {top: 10, left: 10, bottom: 10, right: 10},
  urls: {
    website: {
      blog: {
        initialVerificationAnnouncement: 'https://example.test/verification',
      },
    },
  },
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (e: unknown) => String(e),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  native: (v: unknown) => (mockWeb ? undefined : v),
  useBreakpoints: () => ({gtMobile: mockGtMobile}),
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
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, TextInput} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Outer: View,
    ScrollableInner: ({
      header,
      children,
      ...rest
    }: {
      header: ReactNode
      children: ReactNode
    }) => R.createElement(View, rest, header, children),
    Header: ({
      renderLeft,
      children,
    }: {
      renderLeft: () => ReactNode
      children: ReactNode
    }) => R.createElement(View, null, renderLeft(), children),
    HeaderText: Text,
    Input: (props: React.ComponentProps<typeof TextInput>) =>
      R.createElement(TextInput, {...props, testID: 'handle-input'}),
    useDialogContext: () => mockControl,
  }
})
jest.mock('#/components/forms/TextField', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Root: View, Icon: () => null, LabelText: Text, SuffixText: Text}
})
jest.mock('#/components/forms/SegmentedControl', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Root: ({
      onChange,
      children,
    }: {
      onChange: (value: string) => void
      children: ReactNode
    }) => {
      mockOnSegmentChange = onChange
      return R.createElement(View, null, children)
    },
    Item: ({
      value,
      label,
      children,
    }: {
      value: string
      label: string
      children: ReactNode
    }) => {
      return R.createElement(
        Pressable,
        {
          testID: value,
          accessibilityLabel: label,
          onPress: () => mockOnSegmentChange(value),
        },
        children,
      )
    },
    ItemText: Text,
  }
})
jest.mock('#/components/Link', () => ({
  InlineLinkText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/view/com/util/error/LegacyErrorScreen', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Pressable, Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
  const mockComponentAlias = (p: {
    message: string
    details: string
    onPressTryAgain: () => void
  }) =>
    R.createElement(
      Pressable,
      {testID: 'retry', onPress: p.onPressTryAgain},
      R.createElement(Text, null, p.message, p.details),
    )
  return {
    ErrorScreen: mockComponentAlias,
    make: mockComponentAlias,
  }
})
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowLeft_Stroke2_Corner0_Rounded: () => null,
  ArrowRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconAt', () => ({
  At_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCheck', () => ({
  CheckThick_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconSquareBehindSquare4', () => ({
  SquareBehindSquare4_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('./CopyButton', () => ({
  CopyButton:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/screens/Settings/components/CopyButton', () => ({
  CopyButton:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('react-native-reanimated', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: {View},
    LayoutAnimationConfig: View,
    get FadeIn() {
      return mockAnimations.FadeIn
    },
    get FadeOut() {
      return mockAnimations.FadeOut
    },
    get LinearTransition() {
      return mockAnimations.LinearTransition
    },
    get SlideInLeft() {
      return mockAnimations.SlideInLeft
    },
    get SlideInRight() {
      return mockAnimations.SlideInRight
    },
    get SlideOutLeft() {
      return mockAnimations.SlideOutLeft
    },
    get SlideOutRight() {
      return mockAnimations.SlideOutRight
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
  if (value instanceof Error) return {name: value.name, message: value.message}
  if (typeof value === 'function') return '[callback]'
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
async function settle() {
  await act(async () => {
    await new Promise(resolve => setTimeout(resolve, 30))
  })
}
it('preserves loading, refetch, validation and ordered update/refresh on the provided handle page', async () => {
  for (const local of locales)
    for (const web of [false, true])
      for (const scenario of [
        'loading',
        'serviceError',
        'verified',
        'success',
        'taken',
        'reserved',
        'long',
        'invalid',
        'rate',
        'other',
        'raw',
      ]) {
        const run = async () => {
          mockEvents.length = 0
          mockWeb = web
          mockGtMobile = web
          mockVerified = scenario === 'verified'
          mockService =
            scenario === 'loading'
              ? undefined
              : {availableUserDomains: ['.bsky.social']}
          mockServiceError =
            scenario === 'serviceError' ? new Error('mock service') : undefined
          mockUpdateError = (
            {
              taken: new Error('Handle already taken xxx'),
              reserved: new Error('Reserved handle'),
              long: new Error('Handle too long'),
              invalid: new Error('Input/handle must be a valid handle'),
              rate: new Error('Rate Limit Exceeded'),
              other: new Error('Other'),
              raw: 'raw error',
            } as Record<string, unknown>
          )[scenario]
          const client = new QueryClient({
            defaultOptions: {mutations: {retry: false}},
          })
          jest.spyOn(client, 'invalidateQueries').mockImplementation(opts => {
            mockEvents.push(['invalidate', opts])
            return Promise.resolve()
          })
          const r = render(
            createElement(ChangeHandleDialog, {control: mockControl}),
            {wrapper: wrapper(client, local)},
          )
          if (scenario === 'serviceError')
            fireEvent.press(r.getByTestId('retry'))
          else if (scenario !== 'loading') {
            const input = r.getByTestId('handle-input')
            fireEvent.changeText(input, 'ab-')
            expect(r.getAllByRole('button')[1]).toBeDisabled()
            fireEvent.press(r.getAllByRole('button')[1])
            expect(
              mockEvents.filter(e => Array.isArray(e) && e[0] === 'update'),
            ).toEqual([])
            fireEvent.changeText(input, 'alice')
            fireEvent.press(r.getAllByRole('button')[1])
            await settle()
            const result = {
              events: normalize(
                mockEvents.filter(e => !Array.isArray(e) || e[0] !== 'service'),
              ),
            }
            r.unmount()
            client.clear()
            return result
          }
          const result = {events: normalize(mockEvents)}
          r.unmount()
          client.clear()
          return result
        }
        const result = await run()
        if (scenario === 'loading')
          expect(result.events).toContainEqual([
            'service',
            'https://example.test',
          ])
        else if (scenario === 'serviceError')
          expect(result.events).toContain('refetch')
        else {
          expect(result.events).toContainEqual(['update', 'alice.bsky.social'])
          if (!mockUpdateError)
            expect(result.events).toEqual([
              ['update', 'alice.bsky.social'],
              ['invalidate', {queryKey: ['profile', 'did:plc:a']}],
              'refresh',
              'close',
            ])
          else expect(result.events).not.toContain('refresh')
        }
      }
})
it('preserves domain DNS/file panels, mismatch identity, verification, reset and close order', async () => {
  for (const local of locales)
    for (const web of [false, true])
      for (const mismatch of [false, true]) {
        const run = async () => {
          mockEvents.length = 0
          mockWeb = web
          mockGtMobile = web
          mockService = {availableUserDomains: ['.bsky.social']}
          mockServiceError = undefined
          mockUpdateError = undefined
          mockDid = mismatch ? 'did:plc:b' : 'did:plc:a'
          const client = new QueryClient({
            defaultOptions: {mutations: {retry: false}},
          })
          jest.spyOn(client, 'invalidateQueries').mockImplementation(opts => {
            mockEvents.push(['invalidate', opts])
            return Promise.resolve()
          })
          const r = render(
            createElement(ChangeHandleDialog, {control: mockControl}),
            {wrapper: wrapper(client, local)},
          )
          fireEvent.press(r.getAllByRole('button')[2])
          fireEvent.changeText(r.getByTestId('handle-input'), 'example.test')
          fireEvent.press(r.getByTestId('file'))
          fireEvent.press(r.getAllByRole('button')[1])
          await settle()
          if (!mismatch) {
            fireEvent.press(r.getAllByRole('button')[1])
            await settle()
          }
          fireEvent.changeText(
            r.getByTestId('handle-input'),
            'new.example.test',
          )
          const result = {
            events: normalize(
              mockEvents.filter(e => !Array.isArray(e) || e[0] !== 'service'),
            ),
            mutations: client
              .getMutationCache()
              .getAll()
              .map(m => ({
                status: m.state.status,
                error: normalize(m.state.error),
              })),
          }
          r.unmount()
          client.clear()
          return result
        }
        const result = await run()
        expect(result.events).toContainEqual(['resolve', 'example.test'])
        if (mismatch) {
          expect(result.events).not.toContainEqual(['update', 'example.test'])
          expect(result.mutations).toContainEqual({
            status: 'error',
            error: {name: 'DidMismatchError', message: 'DID mismatch'},
          })
        } else {
          expect(result.events).toEqual([
            ['resolve', 'example.test'],
            ['update', 'example.test'],
            ['invalidate', {queryKey: ['profile', 'did:plc:a']}],
            'refresh',
            'close',
          ])
        }
      }
})
