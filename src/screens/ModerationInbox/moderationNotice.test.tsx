import {createElement} from 'react'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {ModerationInboxNoticeDetailsScreen as Port} from './Notice'
const did = 'did:plc:abcdefghijklmnopqrstuvwx',
  service = 'did:plc:bbbbbbbbbbbbbbbbbbbbbbbb'
const mockEvents: unknown[] = []
let mockHasSession = true
let mockAccount: unknown = {did}
let mockQuery: {
  data?: unknown
  isError: boolean
  error?: unknown
  hasNextPage: boolean
  isFetchingNextPage: boolean
  refetch: () => Promise<unknown>
  fetchNextPage: () => Promise<unknown>
}
let mockMutation: {
  isPending: boolean
  isError: boolean
  error?: unknown
  mutateAsync: (input: unknown) => Promise<unknown>
  reset: () => void
}
let mockDialogProps:
  | {
      onClose: () => void
      nativeOptions: unknown
      webOptions: {onBackgroundPress: () => void}
    }
  | undefined
const mockMarkSeen = (input: unknown) => {
  mockEvents.push(['seen', input])
}
const mockInvalidate = (input?: unknown) => {
  mockEvents.push(['invalidate', input])
  return Promise.resolve()
}
const mockControl = {
  open: () => {
    mockEvents.push('open')
  },
  close: (after?: () => void) => {
    mockEvents.push('close')
    after?.()
  },
}
const mockAx = {
  metric: (name: string, props: unknown) => mockEvents.push([name, props]),
}
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#333'},
    text_contrast_high: {color: '#111'},
    bg_contrast_25: {backgroundColor: '#ddd'},
    border_contrast_low: {borderColor: '#bbb'},
  },
  palette: {negative_500: '#d00'},
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockHasSession, currentAccount: mockAccount}),
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLabelDefinitions: () => ({labelDefs: {}}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => undefined,
}))
jest.mock('#/state/queries/labeler', () => ({
  useLabelerInfoQuery: (opts: unknown) => {
    mockEvents.push(['labeler', opts])
    return {data: undefined}
  },
}))
jest.mock('#/state/queries/moderationInboxQueries', () => ({
  useModerationInboxSubjectQuery: (opts: unknown) => {
    mockEvents.push(['query', opts])
    return mockQuery
  },
  useUpdateModerationInboxSeenMutation: (opts: unknown) => {
    mockEvents.push(['seen-options', opts])
    return {mutate: mockMarkSeen}
  },
  useAppealModerationInboxSubjectMutation: () => mockMutation,
  useModerationInboxCacheMutation: () => mockInvalidate,
  isSubjectNotFound: (error: unknown) => error === 'NotFound',
  appealErrorCode: (error: unknown) =>
    typeof error === 'string' ? error : undefined,
}))
jest.mock('#/lib/xrpcErrorPolicy', () => ({
  matchXrpcError: (error: unknown) =>
    typeof error === 'string' ? error : undefined,
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => String(error),
}))
jest.mock('#/lib/moderation', () => ({isAppLabeler: () => false}))
jest.mock('#/lib/constants', () => ({
  MAX_REPORT_REASON_GRAPHEME_LENGTH: 2000,
  webLinks: {
    tos: 'https://example.test/tos',
    community: 'https://example.test/community',
  },
}))
jest.mock('@react-navigation/native', () => ({
  useFocusEffect: (effect: () => void) =>
    jest.requireActual<typeof import('react')>('react').useEffect(() => {
      effect()
    }, [effect]),
}))
jest.mock('#/components/Typography', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Text, H1: Text, H2: Text}
})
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
      SubtitleText: View,
      Slot: View,
    },
  }
})
jest.mock('#/view/screens/NotFound', () => ({
  NotFoundScreen: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {testID: 'not-found'},
      ),
}))
jest.mock('#/components/Loader', () => ({
  Loader: (p: object) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {...p, testID: 'loader'},
      ),
}))
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: (p: {message: string; onPressTryAgain: () => void}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .Pressable,
        {onPress: p.onPressTryAgain, testID: 'error'},
        jest
          .requireActual<typeof import('react')>('react')
          .createElement(
            jest.requireActual<typeof import('react-native')>('react-native')
              .Text,
            null,
            p.message,
          ),
      ),
}))
jest.mock('#/components/Link', () => ({
  InlineLinkText: (p: {children: React.ReactNode; label: string; to: string}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        {accessibilityLabel: p.label, testID: p.to},
        p.children,
      ),
}))
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (p: {
      testID?: string
      label: string
      disabled?: boolean
      onPress: () => void
      children: React.ReactNode
    }) =>
      R.createElement(
        Pressable,
        {
          testID: p.testID,
          accessibilityLabel: p.label,
          disabled: p.disabled,
          onPress: p.onPress,
        },
        p.children,
      ),
    ButtonText: Text,
    ButtonIcon: View,
  }
})
jest.mock('#/components/Admonition', () => ({
  Admonition:
    jest.requireActual<typeof import('react-native')>('react-native').View,
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/components/Dialog', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, TextInput} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    useDialogControl: () => mockControl,
    Outer: (
      p: NonNullable<typeof mockDialogProps> & {children: React.ReactNode},
    ) => {
      mockDialogProps = p
      return R.createElement(View, null, p.children)
    },
    Handle: View,
    ScrollableInner: (p: {
      header: React.ReactNode
      children: React.ReactNode
    }) => R.createElement(View, null, p.header, p.children),
    Header: (p: {
      renderLeft: () => React.ReactNode
      renderRight: () => React.ReactNode
      children: React.ReactNode
    }) =>
      R.createElement(View, null, p.renderLeft(), p.children, p.renderRight()),
    HeaderText: Text,
    Input: TextInput,
  }
})
jest.mock('./components/ReportSubjectPreview', () => {
  const ReportSubjectPreview = (p: object) => {
    mockEvents.push(['preview', p])
    return null
  }
  return {ReportSubjectPreview, make: ReportSubjectPreview}
})
jest.mock('./components/AccountActionTimeline', () => {
  const AccountActionTimeline = (p: object) => {
    mockEvents.push(['timeline', p])
    return null
  }
  return {AccountActionTimeline, make: AccountActionTimeline}
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocalWrapper({children}: {children: React.ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
function normalize(v: unknown): unknown {
  if (typeof v === 'function') return '[callback]'
  if (Array.isArray(v)) return v.map(normalize)
  if (v && typeof v === 'object')
    return Object.fromEntries(
      Object.entries(v).map(([k, value]) => [k, normalize(value)]),
    )
  return v
}
const refetch = () => {
  mockEvents.push('refetch')
  return Promise.resolve()
}
const fetchNextPage = () => {
  mockEvents.push('next')
  return Promise.resolve()
}
const defaultMutation = () => ({
  isPending: false,
  isError: false,
  mutateAsync: (input: unknown) => {
    mockEvents.push(['submit', input])
    return Promise.resolve({updated: true})
  },
  reset: () => {
    mockEvents.push('reset')
  },
})
beforeEach(() => {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockHasSession = true
  mockAccount = {did}
  mockQuery = {
    isError: false,
    hasNextPage: false,
    isFetchingNextPage: false,
    refetch,
    fetchNextPage,
  }
  mockMutation = defaultMutation()
  mockEvents.length = 0
  mockDialogProps = undefined
})
type Props = Parameters<typeof Port>[0]
const route = (moderationService: unknown, subject: unknown) =>
  ({route: {params: {moderationService, subject}}}) as Props
const postUri = 'at://' + did + '/app.bsky.feed.post/a'
const policy = {
  key: 'p1',
  displayName: 'Policy',
  link: 'https://example.test/policy',
}
const action = {
  id: 4294967297,
  type: 'contentRemoved',
  createdAt: '2026-01-01T04:05:06Z',
  policies: [policy],
}
const base = {
  src: service,
  subject: {uri: postUri, cid: 'cid'},
  enforcement: {state: 'removed'},
  actions: [action],
  availableActions: ['appeal'],
  isRead: false,
  createdAt: '2026-01-01T04:05:06Z',
  updatedAt: '2026-01-02T04:05:06Z',
}
function capture(Component: typeof Port, props: Props, local = locales[0]) {
  mockEvents.length = 0
  const r = render(createElement(Component, props), {wrapper: wrapper(local)})
  const tree = normalize(r.toJSON())
  const button = r.queryByTestId('error')
  if (button) fireEvent.press(button)
  const more = r.queryByTestId('moderationInboxOlderActionsBtn')
  if (more) fireEvent.press(more)
  const start = r.queryByTestId('moderationInboxAppealBtn')
  if (start) fireEvent.press(start)
  const events = [...mockEvents]
  r.unmount()
  return {tree, events}
}
it('validates account and record routes before marking a notice viewed', () => {
  for (const local of [locales[0]])
    for (const moderationService of [service, 'invalid'])
      for (const subject of [
        did,
        postUri,
        'at://alice.example/app.bsky.feed.post/a',
        'invalid',
      ])
        for (const hasSession of [true, false]) {
          mockHasSession = hasSession
          for (const error of [undefined, 'NotFound', 'Network']) {
            mockQuery = {
              isError: error !== undefined,
              error,
              refetch,
              fetchNextPage,
              hasNextPage: false,
              isFetchingNextPage: false,
            }
            const result = capture(
              Port,
              route(moderationService, subject),
              local,
            )
            const valid =
              moderationService === service &&
              (subject === did || subject === postUri) &&
              hasSession &&
              error !== 'NotFound'
            expect(
              result.events.some(
                e => Array.isArray(e) && e[0] === 'moderation:inbox:viewNotice',
              ),
            ).toBe(valid)
            if (!valid)
              expect(JSON.stringify(result.tree)).toContain('not-found')
          }
        }
})
it('preserves raw report identity, marks seen and loads older actions', () => {
  for (const local of locales)
    for (const subject of [{did}, base.subject])
      for (const appeal of [undefined, {state: 'pending'}]) {
        const current = {...action, labels: ['porn']}
        const data = {
          ...base,
          subject,
          enforcement: {state: 'removed'},
          actions: [current],
          appeal,
          availableActions: appeal ? [] : ['appeal'],
        }
        mockQuery = {
          isError: false,
          refetch,
          fetchNextPage,
          hasNextPage: true,
          isFetchingNextPage: false,
          data: {pages: [data, {...data, actions: [{...action, id: 2}]}]},
        }
        const p = capture(Port, route(service, postUri), local)
        expect(p.events).toContainEqual(['seen', {sections: ['subjects']}])
        expect(p.events).toContain('next')
        expect(p.events.includes('open')).toBe(!appeal)
        for (const event of p.events)
          if (Array.isArray(event) && event[0] === 'preview')
            expect((event[1] as {report: unknown}).report).toBe(data)
      }
})
it('guards duplicate submission and resets the reason only when closed', async () => {
  async function scenario(Component: typeof Port, success: boolean) {
    let settle!: (v?: unknown) => void
    const p = new Promise((resolve, reject) => {
      settle = success ? resolve : reject
    })
    mockMutation = {
      ...defaultMutation(),
      mutateAsync: input => {
        mockEvents.push(['submit', input])
        return p
      },
    }
    mockQuery = {
      isError: false,
      refetch,
      fetchNextPage,
      hasNextPage: false,
      isFetchingNextPage: false,
      data: {pages: [base]},
    }
    mockEvents.length = 0
    const r = render(createElement(Component, route(service, postUri)), {
      wrapper: wrapper(locales[1]),
    })
    const submit = () => r.getByTestId('moderationInboxAppealSubmitBtn')
    const input = () => r.getByTestId('moderationInboxAppealInput')
    expect(
      (submit().props.accessibilityState as {disabled?: boolean} | undefined)
        ?.disabled,
    ).toBe(true)
    fireEvent.changeText(input(), '👨‍👩‍👧‍👦'.repeat(2001))
    expect(
      (submit().props.accessibilityState as {disabled?: boolean} | undefined)
        ?.disabled,
    ).toBe(true)
    fireEvent.changeText(input(), '  review this  ')
    expect(
      (submit().props.accessibilityState as {disabled?: boolean} | undefined)
        ?.disabled,
    ).not.toBe(true)
    fireEvent.press(submit())
    fireEvent.press(submit())
    expect(
      mockEvents.filter(x => Array.isArray(x) && x[0] === 'submit'),
    ).toHaveLength(1)
    await act(async () => {
      settle(success ? {updated: true} : new Error('failed'))
      await Promise.resolve()
    })
    expect(input().props.value).toBe('  review this  ')
    if (!success)
      await act(async () => {
        fireEvent.press(submit())
        await Promise.resolve()
      })
    act(() => mockDialogProps?.onClose())
    expect(input().props.value).toBe('')
    const out = [...mockEvents]
    r.unmount()
    return out
  }
  for (const success of [true, false]) {
    const events = await scenario(Port, success)
    expect(
      events.filter(e => Array.isArray(e) && e[0] === 'submit'),
    ).toHaveLength(success ? 1 : 2)
    expect(events.includes('close')).toBe(success)
    expect(events.some(e => Array.isArray(e) && e[0] === 'invalidate')).toBe(
      success,
    )
    expect(events).toContain('reset')
  }
})

it('shows a reload action for recognized errors and passes native dismissal guard', () => {
  for (const local of [locales[0]])
    for (const error of ['AlreadyAppealed', undefined])
      for (const pending of [false, true]) {
        function run(Component: typeof Port) {
          mockMutation = {
            ...defaultMutation(),
            isPending: pending,
            isError: true,
            error,
          }
          mockQuery = {
            isError: false,
            refetch,
            fetchNextPage,
            hasNextPage: false,
            isFetchingNextPage: false,
            data: {pages: [base]},
          }
          mockEvents.length = 0
          const r = render(createElement(Component, route(service, postUri)), {
            wrapper: wrapper(local),
          })
          fireEvent.changeText(
            r.getByTestId('moderationInboxAppealInput'),
            'appeal',
          )
          const tree = normalize(r.toJSON()),
            native = mockDialogProps?.nativeOptions
          mockDialogProps?.webOptions.onBackgroundPress()
          const reload =
            local.locale === 'en' ? r.queryByLabelText('Reload notice') : null
          if (reload) fireEvent.press(reload)
          const events = [...mockEvents]
          r.unmount()
          return {tree, native, events}
        }
        const result = run(Port)
        expect(result.native).toEqual({preventDismiss: pending})
        expect(
          result.events.some(e => Array.isArray(e) && e[0] === 'invalidate'),
        ).toBe(Boolean(error))
      }
})
