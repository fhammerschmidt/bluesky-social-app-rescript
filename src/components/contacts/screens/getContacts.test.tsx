import {createElement, type ReactNode} from 'react'
import {Alert} from 'react-native'
import {upsertProfile as mockUpsert} from '@bsky/sdk'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, fireEvent, render, waitFor} from '@testing-library/react-native'
import examples from 'libphonenumber-js/examples.mobile.json'
import {getExampleNumber} from 'libphonenumber-js/max'

import {messages as de} from '#/locale/locales/de/messages'
import {Context as OnboardingContext} from '#/screens/Onboarding/state'
import {app as mockApp} from '#/lexicons'
import {createOptionalPreparation} from '../../../../packages/bindings/src/NativeControlNative'
import {GetContacts} from './GetContacts'

function mockReject(reason: unknown): Promise<never> {
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
  return Promise.reject(reason)
}
function mockThrow(reason: unknown): never {
  // oxlint-disable-next-line typescript/only-throw-error -- verify raw native throws
  throw reason
}
const mockEvents: unknown[] = []
const mockProfile = {
  did: 'did:plc:synthetic-profile',
  handle: 'synthetic.example',
}
const mockSymbol = Symbol('opaque synthetic field')
const mockBlob = {opaque: 'synthetic-blob', [mockSymbol]: 42}
const mockErrorSymbol = Symbol('synthetic profile failure')
let mockRecord: Record<PropertyKey, unknown> | null
let mockReturnedRecord: Record<PropertyKey, unknown> | undefined
function getProfileResult() {
  return mockReturnedRecord
}
type Permission = {
  granted: boolean
  canAskAgain: boolean
  accessPrivileges?: 'all' | 'limited' | 'none'
}
let mockFirstPermission: Permission
let mockRequestedPermission: Permission
let mockReadFailure: unknown
let mockImportFailure: unknown
let mockPrepFailure: unknown
let mockBlobFailure: unknown
let mockNoMatches = false,
  mockNoContacts = false,
  mockCap = false,
  mockDeferredRead = false,
  mockDeferredImport = false
let mockFinishRead: () => void = () => {},
  mockFinishImport: () => void = () => {}
let mockPlatform: 'ios' | 'android' = 'ios'
const mockContacts = [
  {
    id: 'one',
    contactType: 'person',
    name: 'Synthetic One',
    phoneNumbers: [
      {number: getExampleNumber('GB', examples)!.number, countryCode: 'GB'},
    ],
  },
  {
    id: 'two',
    contactType: 'person',
    name: 'Synthetic Two',
    phoneNumbers: [{number: '+12025550124', countryCode: 'US'}],
  },
  {
    id: 'company',
    contactType: 'company',
    name: 'Synthetic Company',
    phoneNumbers: [{number: '+12025550125'}],
  },
  {
    id: 'empty',
    contactType: 'person',
    name: 'Synthetic Empty',
    phoneNumbers: [],
  },
]
const mockPds = {
  call: async (
    method: unknown,
    update: (value: unknown) => Promise<Record<PropertyKey, unknown>>,
  ) => {
    if (method !== mockUpsert)
      throw new Error('Unexpected non-synthetic PDS method')
    mockEvents.push('profile.call')
    if (mockPrepFailure) mockThrow(mockPrepFailure)
    mockReturnedRecord = await update(mockRecord)
    mockEvents.push(['profile.result', mockReturnedRecord])
    return {synthetic: true}
  },
}
const mockClient = {
  call: (method: unknown, params: unknown) => {
    if (method !== mockApp.bsky.contact.importContacts)
      throw new Error('Unexpected non-synthetic SDK method')
    mockEvents.push(['import', params])
    const response = {
      matchesAndContactIndexes: mockNoMatches
        ? []
        : [{contactIndex: 0, match: mockProfile}],
    }
    if (mockDeferredImport)
      return new Promise((resolve, reject) => {
        mockFinishImport = () => {
          if (mockImportFailure) {
            // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
            reject(mockImportFailure)
          } else {
            resolve(response)
          }
        }
      })
    return mockImportFailure
      ? mockReject(mockImportFailure)
      : Promise.resolve(response)
  },
}
jest.mock('#/state/session', () => ({
  usePdsClient: () => mockPds,
  useAppviewClient: () => mockClient,
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (...args: unknown[]) => mockEvents.push(['error', ...args]),
    debug: (...args: unknown[]) => mockEvents.push(['debug', ...args]),
  },
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (err: unknown) => String(err),
  isNetworkError: (err: unknown) => err === 'network',
}))
jest.mock('#/lib/xrpcErrorPolicy', () => ({
  matchXrpcError: (reason: unknown, method: unknown) => {
    mockEvents.push([
      'match',
      method === mockApp.bsky.contact.importContacts
        ? 'importContacts'
        : method,
    ])
    return typeof reason === 'string' ? reason : undefined
  },
}))
jest.mock('#/lib/api/UploadBlob', () => ({
  uploadBlob: (client: unknown, uri: string, mime: string) => {
    mockEvents.push(['blob', client === mockPds, uri, mime])
    return mockBlobFailure
      ? mockReject(mockBlobFailure)
      : Promise.resolve({blob: mockBlob})
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/screens/Onboarding/state', () => ({
  Context: jest
    .requireActual<typeof import('react')>('react')
    .createContext(null),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  tokens: {space: {xl: 24}},
  useGutters: (value: unknown) => ({gutters: value}),
  ios: (value: unknown) => (mockPlatform === 'ios' ? value : undefined),
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({top: 36, bottom: 32, left: 0, right: 0}),
}))
jest.mock('expo-contacts/legacy', () => ({
  getPermissionsAsync: () => {
    mockEvents.push('permission.get')
    return Promise.resolve(mockFirstPermission)
  },
  requestPermissionsAsync: () => {
    mockEvents.push('permission.request')
    return Promise.resolve(mockRequestedPermission)
  },
  Fields: {
    FirstName: 'firstName',
    LastName: 'lastName',
    PhoneNumbers: 'phoneNumbers',
    Image: 'image',
  },
  getContactsAsync: (params: unknown) => {
    mockEvents.push(['contacts.read', params])
    const response = {data: mockNoContacts ? [] : mockContacts}
    if (mockDeferredRead)
      return new Promise((resolve, reject) => {
        mockFinishRead = () => {
          if (mockReadFailure) {
            // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
            reject(mockReadFailure)
          } else {
            resolve(response)
          }
        }
      })
    return mockReadFailure
      ? mockReject(mockReadFailure)
      : Promise.resolve(response)
  },
}))
jest.mock('../contacts', () => {
  const actual = jest.requireActual<typeof import('../contacts')>('../contacts')
  return {
    ...actual,
    normalizeContactBook: (
      ...args: Parameters<typeof actual.normalizeContactBook>
    ) => {
      mockEvents.push('normalize')
      if (mockCap)
        return {
          phoneNumbers: Array.from({length: 1005}, (_, i) => 'synthetic-' + i),
          indexToContactId: new Map([[0, 'one']]),
        }
      return actual.normalizeContactBook(...args)
    },
  }
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Layout', () => ({
  Content:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {Text, Pressable, View} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: () => R.createElement(View, {testID: 'loading'}),
    Button: ({
      label,
      disabled,
      onPress,
      children,
      ...rest
    }: {
      label: string
      disabled?: boolean
      onPress: () => void
      children: ReactNode
    }) =>
      R.createElement(
        Pressable,
        {
          ...rest,
          accessibilityRole: 'button',
          accessibilityLabel: label,
          disabled,
          onPress,
          testID: 'button-' + label,
        },
        children,
      ),
  }
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return '[callback]'
  if (typeof value === 'symbol') return 'symbol:' + value.description
  if (value instanceof Error) return {name: value.name, message: value.message}
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(value).map(k => [
        typeof k === 'symbol' ? 'symbol:' + k.description : k,
        normalize((value as Record<PropertyKey, unknown>)[k]),
      ]),
    )
  return value
}
type Scenario = {
  first?: Permission
  requested?: Permission
  readFailure?: unknown
  importFailure?: unknown
  prepFailure?: unknown
  blobFailure?: unknown
  noMatches?: boolean
  noContacts?: boolean
  cap?: boolean
  deferredRead?: boolean
  deferredImport?: boolean
  onboarding?: boolean
  contextAbsent?: boolean
  image?: boolean
  existing?: boolean
  emptyCreatedAt?: boolean
  cancelOnly?: boolean
}
const allowed: Permission = {
  granted: true,
  canAskAgain: true,
  accessPrivileges: 'all',
}
const denied: Permission = {
  granted: false,
  canAskAgain: false,
  accessPrivileges: 'none',
}
const ask: Permission = {granted: false, canAskAgain: true}

async function exercise(
  scenario: Scenario,
  locale: (typeof locales)[number],
  platform: typeof mockPlatform,
) {
  jest.useFakeTimers().setSystemTime(new Date('2026-01-01T00:00:00Z'))
  i18n.loadAndActivate({
    locale: locale.locale,
    messages: locale.locale === 'de' ? de : {},
  })
  mockEvents.length = 0
  mockReturnedRecord = undefined
  mockFirstPermission = scenario.first ?? allowed
  mockRequestedPermission = scenario.requested ?? allowed
  mockReadFailure = scenario.readFailure
  mockImportFailure = scenario.importFailure
  mockPrepFailure = scenario.prepFailure
  mockBlobFailure = scenario.blobFailure
  mockNoMatches = !!scenario.noMatches
  mockNoContacts = !!scenario.noContacts
  mockCap = !!scenario.cap
  mockDeferredRead = !!scenario.deferredRead
  mockDeferredImport = !!scenario.deferredImport
  mockPlatform = platform
  mockRecord = scenario.existing
    ? {
        displayName: 'Synthetic Old',
        createdAt: scenario.emptyCreatedAt ? '' : '2020-01-01T00:00:00.000Z',
        [mockSymbol]: 'retained',
        extra: {opaque: true},
      }
    : null
  const query = new QueryClient({
    defaultOptions: {mutations: {retry: false, gcTime: Infinity}},
  })
  query.setQueryData(['find-contacts', 'sync-status'], {synthetic: true})
  const invalidate = query.invalidateQueries.bind(query)
  const spy = jest
    .spyOn(query, 'invalidateQueries')
    .mockImplementation((...args) => {
      mockEvents.push(['invalidate', ...args])
      return invalidate(...args)
    })
  const alert = jest.spyOn(Alert, 'alert').mockImplementation((...args) => {
    mockEvents.push(['alert', ...args])
  })
  const dispatch = (value: unknown) => mockEvents.push(['dispatch', value])
  const ctx =
    scenario.onboarding && !scenario.contextAbsent
      ? {
          state: {
            profileStepResults: scenario.image
              ? {imageUri: 'file:///synthetic.png', imageMime: 'image/png'}
              : {},
          },
          dispatch: () => {},
        }
      : null
  const props = {
    state: {
      step: '3: get contacts' as const,
      phoneCountryCode: 'US' as const,
      phoneNumber: '2025550123',
      token: 'synthetic-token',
    },
    dispatch,
    context: scenario.onboarding
      ? ('Onboarding' as const)
      : ('Standalone' as const),
    onCancel: () => mockEvents.push('cancel'),
  }
  const tree = render(
    <QueryClientProvider client={query}>
      <I18nProvider i18n={locale}>
        <OnboardingContext.Provider
          value={
            ctx as unknown as React.ComponentProps<
              typeof OnboardingContext.Provider
            >['value']
          }>
          {createElement(GetContacts, props)}
        </OnboardingContext.Provider>
      </I18nProvider>
    </QueryClientProvider>,
  )
  const snapshots: unknown[] = [normalize(tree.toJSON())]
  try {
    if (!scenario.cancelOnly) {
      fireEvent.press(tree.getAllByRole('button')[0])
      await waitFor(() => expect(mockEvents).toContain('permission.get'))
      if (scenario.deferredRead) {
        await waitFor(() =>
          expect(
            mockEvents.some(x => Array.isArray(x) && x[0] === 'contacts.read'),
          ).toBe(true),
        )
        snapshots.push(normalize(tree.toJSON()))
        await act(async () => {
          mockFinishRead()
          await Promise.resolve()
        })
      }
      if (scenario.deferredImport) {
        await waitFor(() =>
          expect(
            mockEvents.some(x => Array.isArray(x) && x[0] === 'import'),
          ).toBe(true),
        )
        await waitFor(() =>
          expect(tree.queryByTestId('loading')).not.toBeNull(),
        )
        snapshots.push(normalize(tree.toJSON()))
        await act(async () => {
          mockFinishImport()
          await Promise.resolve()
        })
      }
      await waitFor(() => expect(query.isMutating()).toBe(0))
      await act(async () => {
        jest.advanceTimersByTime(0)
        await Promise.resolve()
      })
      snapshots.push(normalize(tree.toJSON()))
    }
    fireEvent.press(tree.getAllByRole('button').at(-1)!)
    const profileResult = getProfileResult()
    if (profileResult && mockRecord) expect(profileResult).toBe(mockRecord)
    if (profileResult && scenario.image && !scenario.blobFailure)
      expect(profileResult.avatar).toBe(mockBlob)
    const success = mockEvents.find(x => {
      if (!Array.isArray(x) || x[0] !== 'dispatch') return false
      const action: unknown = x[1]
      return (
        typeof action === 'object' &&
        action !== null &&
        'type' in action &&
        action.type === 'SYNC_CONTACTS_SUCCESS'
      )
    }) as
      | [
          string,
          {
            payload: {
              matches: {profile: unknown; contact: unknown}[]
              contacts: unknown[]
            }
          },
        ]
      | undefined
    if (success?.[1].payload.matches.length) {
      expect(success[1].payload.matches[0].profile).toBe(mockProfile)
      expect(success[1].payload.matches[0].contact).toBe(mockContacts[0])
    }
    return {
      snapshots,
      events: mockEvents.slice(),
      profile: profileResult,
      invalidated: query.getQueryState(['find-contacts', 'sync-status'])
        ?.isInvalidated,
    }
  } finally {
    tree.unmount()
    query.clear()
    spy.mockRestore()
    alert.mockRestore()
    jest.useRealTimers()
  }
}
test('permission branches request only when allowed, without address read or import when denied', async () => {
  for (const platform of ['ios', 'android'] as const) {
    for (const first of [denied, ask]) {
      const result = await exercise(
        {first, requested: denied},
        locales[0],
        platform,
      )
      expect(result.events).toContainEqual([
        'metric',
        'contacts:permission:request',
        {
          status: 'denied',
          accessLevelIOS: platform === 'ios' ? 'none' : undefined,
        },
      ])
      expect(result.events).toContainEqual([
        'alert',
        "You've denied access to your contacts",
        "You'll need to go to the System Settings for Bluesky and give permission if you want to use this feature.",
        [{text: 'OK', style: 'default'}],
      ])
      expect(result.events).not.toContainEqual([
        'contacts.read',
        expect.anything(),
      ])
      expect(result.events).not.toContainEqual(['import', expect.anything()])
      expect(result.invalidated).toBe(false)
      expect(result.events.includes('permission.request')).toBe(first === ask)
    }
  }
})
test('real filtered contacts import has exact dispatch/metric/invalidation sequence and pending UI', async () => {
  const result = await exercise(
    {deferredRead: true, deferredImport: true},
    locales[0],
    'ios',
  )
  expect(result.events).toContainEqual([
    'contacts.read',
    {fields: ['firstName', 'lastName', 'phoneNumbers', 'image']},
  ])
  expect(result.events).toContainEqual([
    'dispatch',
    {
      type: 'GET_CONTACTS_SUCCESS',
      payload: {contacts: mockContacts.slice(0, 2)},
    },
  ])
  expect(result.events).toContainEqual([
    'import',
    {
      token: 'synthetic-token',
      contacts: [mockContacts[0].phoneNumbers[0].number, '+12025550124'],
    },
  ])
  expect(result.events).toContainEqual([
    'metric',
    'contacts:import:success',
    {contactCount: 2, matchCount: 1, entryPoint: 'Standalone'},
  ])
  expect(result.events.slice(-3)).toEqual([
    [
      'dispatch',
      {
        type: 'SYNC_CONTACTS_SUCCESS',
        payload: {
          matches: [{profile: mockProfile, contact: mockContacts[0]}],
          contacts: [mockContacts[1]],
        },
      },
    ],
    ['invalidate', {queryKey: ['find-contacts', 'sync-status']}],
    'cancel',
  ])
  expect(result.invalidated).toBe(true)
  expect(JSON.stringify(result.snapshots)).toContain('Finding friends...')
})
test('upload caps at 1000 and empty normalization skips SDK import', async () => {
  const cap = await exercise({cap: true}, locales[0], 'ios')
  const call = cap.events.find(
    value => Array.isArray(value) && value[0] === 'import',
  ) as [string, {contacts: string[]; token: string}]
  expect(call[1].contacts).toHaveLength(1000)
  expect(call[1].contacts[999]).toBe('synthetic-999')
  const empty = await exercise({noContacts: true}, locales[0], 'ios')
  expect(empty.events).not.toContainEqual(['import', expect.anything()])
  expect(empty.events).toContainEqual([
    'metric',
    'contacts:import:failure',
    {reason: 'noValidNumbers', entryPoint: 'Standalone'},
  ])
  expect(empty.events).toContainEqual([
    'dispatch',
    {type: 'SYNC_CONTACTS_SUCCESS', payload: {matches: [], contacts: []}},
  ])
})
test('failures preserve native raw reason, no success sync dispatch or invalidation', async () => {
  const cases = [
    ['network', 'There was a problem with your internet connection'],
    ['TooManyContacts', 'Too many contacts'],
    ['InvalidToken', 'Could not upload contacts. You need to re-verify'],
    [
      mockErrorSymbol,
      'Could not upload contacts. Symbol(synthetic profile failure)',
    ],
  ] as const
  for (const [importFailure, message] of cases) {
    const result = await exercise({importFailure}, locales[0], 'ios')
    expect(result.events).toContainEqual([
      'toast',
      expect.stringContaining(message),
      {type: 'error'},
    ])
    expect(result.invalidated).toBe(false)
    if (importFailure === mockErrorSymbol) {
      expect(result.events).toContainEqual([
        'error',
        'Error uploading contacts',
        {safeMessage: mockErrorSymbol},
      ])
    }
  }
  const readFailure = new Error('synthetic read')
  const read = await exercise({readFailure}, locales[0], 'ios')
  expect(read.events).toContainEqual([
    'error',
    'Error getting contacts',
    {safeMessage: readFailure},
  ])
  expect(read.events).not.toContainEqual(['import', expect.anything()])
})
test('onboarding profile preserves original record, eager blob, unknown fields and best effort error behavior', async () => {
  const existing = await exercise(
    {onboarding: true, image: true, existing: true},
    locales[0],
    'ios',
  )
  expect(existing.profile).toEqual({
    displayName: '',
    createdAt: '2020-01-01T00:00:00.000Z',
    [mockSymbol]: 'retained',
    extra: {opaque: true},
    avatar: mockBlob,
  })
  const blobIndex = existing.events.findIndex(
    value => Array.isArray(value) && value[0] === 'blob',
  )
  expect(existing.events[blobIndex + 1]).toBe('profile.call')
  expect(existing.events[blobIndex + 3]).toBe('normalize')
  for (const scenario of [
    {onboarding: true, prepFailure: mockErrorSymbol},
    {onboarding: true, image: true, blobFailure: mockErrorSymbol},
  ]) {
    const result = await exercise(scenario, locales[0], 'ios')
    expect(result.events).toContainEqual([
      'debug',
      'Error creating profile record:',
      {safeMessage: mockErrorSymbol},
    ])
    expect(result.events).toContainEqual(['import', expect.anything()])
  }
  const absent = await exercise(
    {onboarding: true, contextAbsent: true},
    locales[0],
    'ios',
  )
  expect(absent.events).not.toContain('profile.call')
  expect(absent.events).toContainEqual([
    'metric',
    'onboarding:contacts:contactsShared',
    {},
  ])
})
test('cancel without permission prompt never reaches native reads or SDK', async () => {
  const result = await exercise({cancelOnly: true}, locales[1], 'android')
  expect(result.events).toEqual(['cancel'])
})
test('optional preparation native control matches inline async traces including raw throws', async () => {
  const reason = Symbol('synthetic raw')
  for (const prep of ['skip', 'ok', 'reject', 'throw'] as const)
    for (const next of ['immediate', 'ok', 'reject', 'throw'] as const) {
      async function run(useHelper: boolean) {
        const trace: string[] = []
        const start = () => {
          trace.push('prepare')
          if (prep === 'throw') mockThrow(reason)
          return prep === 'reject'
            ? mockReject(reason)
            : Promise.resolve('prepared')
        }
        const onError = (err: unknown) => {
          expect(err).toBe(reason)
          trace.push('logged')
        }
        const select = () => {
          trace.push('select')
          if (next === 'throw') mockThrow(reason)
          if (next === 'immediate')
            return {kind: 'immediate' as const, result: 'result'}
          return {
            kind: 'await' as const,
            pending:
              next === 'reject'
                ? mockReject(reason)
                : Promise.resolve('response'),
            finish: (value: string) => {
              expect(value).toBe('response')
              trace.push('finish')
              return 'result'
            },
          }
        }
        const direct = async () => {
          if (prep !== 'skip') {
            try {
              await start()
            } catch (err) {
              onError(err)
            }
          }
          const selected = select()
          if (selected.kind === 'immediate') return selected.result
          const value = await selected.pending
          return selected.finish(value)
        }
        const promise = useHelper
          ? createOptionalPreparation(
              () => (prep === 'skip' ? undefined : start),
              onError,
              select,
            )(undefined)
          : direct()
        trace.push('called')
        const settled = promise.then(
          value => {
            expect(value).toBe('result')
            trace.push('fulfilled')
          },
          err => {
            expect(err).toBe(reason)
            trace.push('rejected')
          },
        )
        for (let i = 0; i < 8; i++) {
          await Promise.resolve()
          trace.push('turn' + i)
        }
        await settled
        return trace
      }
      expect(await run(true)).toEqual(await run(false))
    }
})
