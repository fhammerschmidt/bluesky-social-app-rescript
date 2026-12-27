import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render, renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {AccountActionTimeline as Timeline} from './AccountActionTimeline'
import {useActionedSubjectLabels as Hook} from './hooks/useActionedSubjectLabels'
type InlineProps = {children: React.ReactNode; to: string; label: string}
const mockInline = jest.fn<void, [InlineProps]>()
const did = 'did:plc:abcdefghijklmnopqrstuvwx',
  src = 'did:plc:bbbbbbbbbbbbbbbbbbbbbbbb'
const subject = {$type: 'com.atproto.admin.defs#repoRef', did} as const
const policy = {
  key: 'p1',
  displayName: 'Policy',
  link: 'https://example.test/guidelines',
} as const
const createdAt = '2026-01-01T04:05:06Z',
  updatedAt = '2026-01-02T04:05:06Z'
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: '#ccc'},
    border_contrast_low: {borderColor: '#eee'},
    text_contrast_medium: {color: '#333'},
  },
  palette: {primary_500: '#d33', contrast_100: '#aaa', contrast_300: '#ccc'},
}
const mockDefs = {
  [src]: [
    {
      identifier: 'custom',
      definedBy: src,
      severity: 'inform',
      blurs: 'none',
      locales: [
        {lang: 'de', name: 'Benutzerdefiniert', description: 'DE'},
        {lang: 'en', name: 'Custom', description: 'EN'},
      ],
    },
    {
      identifier: 'ignored',
      definedBy: did,
      severity: 'inform',
      blurs: 'none',
      locales: [{lang: 'en', name: 'Wrong owner', description: 'Other'}],
    },
  ],
}
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLabelDefinitions: () => ({labelDefs: mockDefs}),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/components/Typography', () => {
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {Text, H2: Text}
})
jest.mock('#/components/Link', () => ({
  InlineLinkText: (props: InlineProps) => {
    mockInline(props)
    return jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').Text,
        null,
        props.children,
      )
  },
}))
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocaleWrapper({children}: {children: React.ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
beforeEach(() => i18n.loadAndActivate({locale: 'en', messages: {}}))
type Item = Parameters<typeof Hook>[0]
it('uses matching labeler definitions, localized global labels and raw fallback', () => {
  const local = locales[1]
  for (const [label, expected] of [
    ['custom', 'Benutzerdefiniert'],
    ['ignored', 'ignored'],
    ['unrecognized', 'unrecognized'],
  ]) {
    const item: Item = {
      src,
      subject,
      enforcement: {state: 'none'},
      latestAction: {id: 1, type: 'labelApplied', createdAt, labels: [label]},
    }
    const r = renderHook(() => Hook(item), {wrapper: wrapper(local)})
    expect(r.result.current?.summary).toContain(expected)
    r.unmount()
  }
})
it('rounds duration and retains original global plural / independent provider boundaries', () => {
  jest.useFakeTimers().setSystemTime(new Date('2026-01-01T06:05:06Z'))
  try {
    for (const [expiresAt, expected] of [
      ['2026-01-01T04:35:05Z', '0 hours'],
      ['2026-01-01T04:35:06Z', '1 hour'],
      ['2026-01-01T06:05:06Z', '2 hours'],
      ['2026-01-01T08:05:06Z', '4 hours'],
    ] as const) {
      const item: Item = {
        src,
        subject,
        enforcement: {state: 'none'},
        latestAction: {
          id: 1,
          type: 'accountSuspended',
          createdAt,
          policies: [policy],
          expiresAt,
        },
      }
      const result = renderHook(() => Hook(item), {
        wrapper: wrapper(locales[0]),
      })
      expect(result.result.current?.summary).toContain(expected)
      expect(result.result.current?.summary?.includes('now expired')).toBe(
        expiresAt <= '2026-01-01T06:05:06Z',
      )
      result.unmount()
    }
  } finally {
    jest.useRealTimers()
  }
})
it('keeps policy order and reversed status in an actual timeline with complete action props', () => {
  type Props = Parameters<typeof Timeline>[0]
  const data: Props['data'] = {
    src,
    subject,
    enforcement: {state: 'none'},
    isRead: false,
    actions: [],
    createdAt,
    updatedAt,
  }
  const actions: Props['actions'] = [
    {
      id: 4294967297,
      type: 'labelApplied',
      createdAt,
      policies: [policy, {...policy, key: 'p2', displayName: 'Second policy'}],
      labels: ['custom'],
    },
    {id: 4294967298, type: 'contentRemoved', createdAt, reversedAt: updatedAt},
  ]
  mockInline.mockClear()
  const local = locales[0]
  const r = render(
    <I18nProvider i18n={local}>
      <Timeline data={data} actions={actions} />
    </I18nProvider>,
  )
  expect(r.getByText('A label was added to your account')).toBeTruthy()
  expect(r.getByText('Label: Custom')).toBeTruthy()
  expect(r.getByText('Action reversed')).toBeTruthy()
  expect(mockInline.mock.calls.map(([p]) => p.label)).toEqual([
    'Policy',
    'Second policy',
  ])
  r.unmount()
  const empty = render(
    <I18nProvider i18n={local}>
      <Timeline data={data} actions={[]} />
    </I18nProvider>,
  )
  expect(empty.toJSON()).toBeNull()
})
