import {createElement, type ReactNode} from 'react'
import {TextInput} from 'react-native'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, fireEvent, render, waitFor} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {BetaFeaturesSettingsScreen as PortSettings} from './BetaFeaturesSettings'
import {BetaFeaturesFeedbackDialog as PortFeedback} from './components/BetaFeaturesFeedbackDialog'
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
let mockAccount: unknown = {did: 'did:plc:a', handle: 'a.test'}
let mockEnabled = true
let mockCaptureError: Error | undefined
let mockPreferences: unknown = {bskyAppState: {isBetaUser: true}}
let mockRefresh: () => Promise<unknown> = () => Promise.resolve()
let mockToggle: (next: boolean) => Promise<void> = () => Promise.resolve()
let mockFeatures = [
  {key: 'one', name: 'One', description: 'Desc 1'},
  {key: 'two', name: 'Two', description: 'Desc 2'},
]
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#333'},
    text_contrast_high: {color: '#000'},
    border_contrast_low: {borderColor: '#bbb'},
  },
  palette: {contrast_100: '#111'},
}
let mockSelectItems: unknown
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  web: (s: unknown) => s,
}))
jest.mock('#/analytics', () => ({
  features: {
    refresh: (p: unknown) => {
      mockEvents.push(['refresh', p])
      return mockRefresh()
    },
  },
  useAnalytics: () => ({
    metric: (name: string, props: unknown) => mockEvents.push([name, props]),
  }),
}))
jest.mock('#/analytics/features', () => ({
  getTargetedFeatures: (local: {locale: string}) => {
    mockEvents.push(['features', local.locale])
    return mockFeatures
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockPreferences}),
  useSetIsBetaUserMutation: () => ({
    mutateAsync: (next: boolean) => {
      mockEvents.push(['toggle', next])
      return mockToggle(next)
    },
  }),
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (name: string, meta: unknown) => mockEvents.push([name, meta]),
  },
}))
jest.mock('#/logger/sentry/SentryRuntime', () => ({
  Sentry: {
    getClient: () => ({getOptions: () => ({enabled: mockEnabled})}),
    captureFeedback: (payload: unknown, options: unknown) => {
      mockEvents.push(['capture', payload, options])
      if (mockCaptureError) throw mockCaptureError
      return 'capture-id'
    },
  },
}))
jest.mock('#/storage', () => ({
  account: {
    set: (key: unknown, value: unknown) =>
      mockEvents.push(['storage', key, value]),
  },
}))
jest.mock('#/env', () => ({IS_WEB: false, IS_NATIVE: true}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Layout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Screen: View,
    Content: View,
    Header: {
      Outer: View,
      BackButton: View,
      Content: View,
      TitleText: Text,
      Slot: View,
    },
  }
})
jest.mock('#/screens/Settings/components/SettingsList', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Container: View,
    Item: View,
    ItemText: Text,
    ContainerComponent$make: View,
    ItemComponent$make: View,
    ItemTextComponent$make: Text,
  }
})
jest.mock('#/components/forms/Toggle', () => ({
  Item: (p: {
    label: string
    disabled: boolean
    value: boolean
    onChange: (v: boolean) => void
    children: ReactNode
  }) => {
    const R = jest.requireActual<typeof import('react')>('react'),
      {Pressable} =
        jest.requireActual<typeof import('react-native')>('react-native')
    return R.createElement(
      Pressable,
      {
        testID: 'beta-toggle',
        accessibilityLabel: p.label,
        disabled: p.disabled,
        onPress: () => p.onChange(!p.value),
      },
      p.children,
    )
  },
  Platform: () => null,
}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (p: {
      label: string
      disabled?: boolean
      onPress: () => void
      children: ReactNode
    }) =>
      R.createElement(
        Pressable,
        {accessibilityLabel: p.label, disabled: p.disabled, onPress: p.onPress},
        p.children,
      ),
    ButtonIcon: View,
    ButtonText: Text,
  }
})
jest.mock('#/components/Admonition', () => ({
  Admonition:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/icons/SvgIconBeaker', () => ({
  Beaker_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBubbleInfo', () => ({
  BubbleInfo_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/view/com/composer/char-progress/CharProgress', () => ({
  CharProgress: () => null,
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Dialog', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, TextInput} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    useDialogContext: () => mockControl,
    useDialogControl: () => mockControl,
    Outer: View,
    Handle: () => null,
    Close: () => null,
    ScrollableInner: View,
    Input: (p: {
      label: string
      value: string
      onChangeText: (v: string) => void
      maxLength: number
    }) =>
      R.createElement(TextInput, {
        accessibilityLabel: p.label,
        value: p.value,
        onChangeText: p.onChangeText,
        maxLength: p.maxLength,
      }),
  }
})
jest.mock('#/components/Select', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  let setValue: (v: string) => void
  return {
    Root: (p: {
      value: string
      onValueChange: (v: string) => void
      children: ReactNode
    }) => {
      setValue = p.onValueChange
      return R.createElement(View, null, p.children)
    },
    Trigger: View,
    ValueText: (p: {placeholder: string}) =>
      R.createElement(Text, null, p.placeholder),
    Icon: () => null,
    Content: (p: {
      items: unknown[]
      renderItem: (item: unknown) => ReactNode
    }) => {
      mockSelectItems = p.items
      return R.createElement(
        View,
        null,
        p.items.map((item, index) =>
          R.createElement(View, {key: index}, p.renderItem(item)),
        ),
      )
    },
    Item: (p: {value: string; label: string; children: ReactNode}) =>
      R.createElement(
        Pressable,
        {accessibilityLabel: p.label, onPress: () => setValue(p.value)},
        p.children,
      ),
    ItemIndicator: () => null,
    ItemText: Text,
  }
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
function makeWrapper(local = locales[0]) {
  const client = new QueryClient({defaultOptions: {mutations: {retry: false}}})
  return {
    client,
    wrapper: ({children}: {children: ReactNode}) => (
      <QueryClientProvider client={client}>
        <I18nProvider i18n={local}>{children}</I18nProvider>
      </QueryClientProvider>
    ),
  }
}
function normalize(value: unknown): unknown {
  if (value instanceof Error) return {message: value.message}
  if (typeof value === 'function') return '[callback]'
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
function init() {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockEvents.length = 0
  mockEnabled = true
  mockCaptureError = undefined
  mockAccount = {did: 'did:plc:a', handle: 'a.test'}
  mockPreferences = {bskyAppState: {isBetaUser: true}}
  mockRefresh = () => Promise.resolve()
  mockToggle = () => Promise.resolve()
  mockFeatures = [
    {key: 'one', name: 'One', description: 'Desc 1'},
    {key: 'two', name: 'Two', description: 'Desc 2'},
  ]
  mockSelectItems = undefined
}
beforeEach(init)
type FeedbackProps = Parameters<typeof PortFeedback>[0]
const control = mockControl as FeedbackProps['control']
it('preserves UTF-16 truncation and selectable features in both locales', () => {
  for (const local of locales)
    for (const betaFeatures of [[], [mockFeatures[0]], mockFeatures])
      for (const description of [undefined, 'Custom'])
        for (const feedback of ['😀'.repeat(151), '  sample  ']) {
          function run(Component: typeof PortFeedback) {
            const {client, wrapper} = makeWrapper(local)
            const r = render(
              createElement(Component, {control, betaFeatures, description}),
              {wrapper},
            )
            fireEvent.changeText(r.UNSAFE_getByType(TextInput), feedback)
            if (betaFeatures.length > 1)
              fireEvent.press(r.getByLabelText('Two'))
            const result = {
              value: r.UNSAFE_getByType(TextInput).props.value as string,
              items: mockSelectItems,
            }
            r.unmount()
            client.clear()
            return result
          }
          const result = run(PortFeedback)
          expect(result.value).toBe(feedback.slice(0, 300))
          if (betaFeatures.length > 1)
            expect(result.items).toEqual([
              {value: 'one', label: 'One'},
              {value: 'two', label: 'Two'},
            ])
        }
})
it('captures feedback only when enabled and handles actual TanStack mutation failure', async () => {
  for (const outcome of ['success', 'disabled', 'throw'])
    for (const account of [undefined, {did: 'did:plc:a', handle: 'a.test'}])
      for (const features of [
        [{key: 'one', name: 'One'}],
        [
          {key: 'one', name: 'One'},
          {key: 'two', name: 'Two'},
        ],
      ]) {
        async function run(Component: typeof PortFeedback) {
          init()
          mockEnabled = outcome !== 'disabled'
          mockCaptureError =
            outcome === 'throw' ? new Error('capture failed') : undefined
          mockAccount = account
          const {client, wrapper} = makeWrapper()
          const r = render(
            createElement(Component, {control, betaFeatures: features}),
            {wrapper},
          )
          if (features.length > 1) fireEvent.press(r.getByLabelText('Two'))
          fireEvent.changeText(
            r.getByLabelText('Share your thoughts…'),
            '  sample  ',
          )
          fireEvent.press(r.getByLabelText('Submit'))
          await waitFor(() =>
            expect(
              mockEvents.some(e => Array.isArray(e) && e[0] === 'toast'),
            ).toBe(true),
          )
          const result = {
            tree: normalize(r.toJSON()),
            events: normalize(mockEvents),
          }
          r.unmount()
          client.clear()
          return result
        }
        await run(PortFeedback)
        const capture = mockEvents.find(
          e => Array.isArray(e) && e[0] === 'capture',
        )
        if (outcome === 'disabled') expect(capture).toBeUndefined()
        else
          expect(capture).toEqual([
            'capture',
            {name: account?.handle, message: 'sample'},
            {
              captureContext: {
                tags: {betaFeature: features.length > 1 ? 'two' : 'one'},
                contexts: {betaFeatures: {keys: features.map(f => f.key)}},
              },
            },
          ])
        expect(mockEvents.includes('close')).toBe(outcome === 'success')
        expect(
          mockEvents.some(
            e =>
              Array.isArray(e) &&
              e[0] === 'Failed to send beta features feedback',
          ),
        ).toBe(outcome !== 'success')
      }
})
it('keeps successful beta toggle, account storage and best-effort refresh distinct from mutation failure', async () => {
  for (const enabled of [false, true])
    for (const account of [undefined, {did: 'did:plc:a', handle: 'a.test'}])
      for (const outcome of ['success', 'toggle-error', 'refresh-error']) {
        async function run(Component: typeof PortSettings) {
          init()
          mockPreferences = {bskyAppState: {isBetaUser: enabled}}
          mockAccount = account
          let finish!: () => void
          mockToggle = () =>
            new Promise((resolve, reject) => {
              finish = () =>
                outcome === 'toggle-error'
                  ? reject(new Error('toggle failed'))
                  : resolve()
            })
          let refreshes = 0
          mockRefresh = () => {
            refreshes++
            return refreshes > 1 && outcome === 'refresh-error'
              ? Promise.reject(new Error('refresh failed'))
              : Promise.resolve()
          }
          const {client, wrapper} = makeWrapper()
          const r = render(
            createElement(Component, {} as Parameters<typeof PortSettings>[0]),
            {wrapper},
          )
          await act(async () => {
            await Promise.resolve()
          })
          fireEvent.press(r.getByTestId('beta-toggle'))
          const pending = normalize(r.toJSON())
          await act(async () => {
            finish()
            await Promise.resolve()
            await Promise.resolve()
          })
          const result = {
            tree: normalize(r.toJSON()),
            events: normalize(
              mockEvents.filter(e => !Array.isArray(e) || e[0] !== 'features'),
            ),
            pending,
          }
          r.unmount()
          client.clear()
          return result
        }
        await run(PortSettings)
        expect(
          mockEvents.some(e => Array.isArray(e) && e[0] === 'storage'),
        ).toBe(Boolean(account) && outcome !== 'toggle-error')
        expect(
          mockEvents.some(
            e => Array.isArray(e) && e[0] === 'betaFeatures:toggle',
          ),
        ).toBe(outcome !== 'toggle-error')
        expect(
          mockEvents.some(
            e => Array.isArray(e) && e[0] === 'Failed to toggle beta features',
          ),
        ).toBe(outcome === 'toggle-error')
      }
})

it('ignores an obsolete asynchronous feature refresh after locale change', async () => {
  async function run(Component: typeof PortSettings) {
    init()
    mockFeatures = [
      {key: 'one', name: 'Initial', description: 'Initial description'},
    ]
    const resolvers: (() => void)[] = []
    mockRefresh = () => new Promise<void>(resolve => resolvers.push(resolve))
    const client = new QueryClient()
    const view = (local: typeof i18n) => (
      <QueryClientProvider client={client}>
        <I18nProvider i18n={local}>
          {createElement(Component, {} as Parameters<typeof PortSettings>[0])}
        </I18nProvider>
      </QueryClientProvider>
    )
    const r = render(view(locales[0]))
    expect(r.getByText('Initial')).toBeTruthy()
    r.rerender(view(locales[1]))
    mockFeatures = [
      {key: 'new', name: 'Latest', description: 'Latest description'},
    ]
    await act(async () => {
      resolvers[1]()
      await Promise.resolve()
    })
    expect(r.getByText('Latest')).toBeTruthy()
    mockFeatures = [
      {key: 'old', name: 'Obsolete', description: 'Obsolete description'},
    ]
    await act(async () => {
      resolvers[0]()
      await Promise.resolve()
    })
    expect(r.queryByText('Obsolete')).toBeNull()
    const result = {tree: normalize(r.toJSON()), events: normalize(mockEvents)}
    r.unmount()
    client.clear()
    return result
  }
  await run(PortSettings)
})
