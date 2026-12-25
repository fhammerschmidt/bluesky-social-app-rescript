import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {AccountStatus as Status} from './AccountStatus'
import {FilterMenu as Filter} from './FilterMenu'
const mockEvents: unknown[] = []
const mockControl = {
  open: () => mockEvents.push('open'),
  close: () => mockEvents.push('close'),
}
const mockAnalytics = {
  metric: (name: string, props: unknown) => mockEvents.push([name, props]),
}
const mockMutation = {
  mutate: (input: unknown) => mockEvents.push(['markSeen', input]),
}
const mockTheme = {
  atoms: {
    text: {color: '#222'},
    text_contrast_medium: {color: '#333'},
    border_contrast_low: {borderColor: '#ddd'},
  },
  palette: {positive_500: '#0a0', negative_500: '#a00', yellow: '#ff0'},
}
const mockTriggerProps = {
  get style() {
    mockEvents.push('spread style')
    return {color: 'pink'}
  },
  get testID() {
    mockEvents.push('spread testID')
    return 'trigger'
  },
  onPress: () => mockEvents.push('trigger'),
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/state/queries/moderationInboxQueries', () => ({
  useUpdateModerationInboxSeenMutation: (opts: unknown) => {
    mockEvents.push(['opts', opts])
    return mockMutation
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Prompt', () => {
  const {View, Text, Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const React = jest.requireActual<typeof import('react')>('react')
  return {
    usePromptControl: () => mockControl,
    Outer: View,
    Content: View,
    Actions: View,
    TitleText: Text,
    DescriptionText: Text,
    Action: (p: {cta: string; onPress: () => void}) =>
      React.createElement(
        Pressable,
        {onPress: p.onPress, testID: 'done'},
        React.createElement(Text, null, p.cta),
      ),
  }
})
jest.mock('#/components/icons/SvgIconCircle', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    V = jest.requireActual<typeof import('react-native')>('react-native').View
  return {
    CircleCheck_Stroke2_Corner0_Rounded: (props: object) =>
      R.createElement(V, {...props, testID: 'circleCheck'}),
    CircleInfo_Stroke2_Corner0_Rounded: (props: object) =>
      R.createElement(V, {...props, testID: 'circleInfo'}),
  }
})
jest.mock('#/components/icons/SvgIconExclamationCircle', () => ({
  ExclamationCircle_Stroke2_Corner0_Rounded: (props: object) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {...props, testID: 'exclamation'},
      ),
}))
jest.mock('#/components/icons/SvgIconChevron', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    V = jest.requireActual<typeof import('react-native')>('react-native').View
  return {
    ChevronRight_Stroke2_Corner0_Rounded: (props: object) =>
      R.createElement(V, {...props, testID: 'right'}),
    ChevronBottom_Stroke2_Corner0_Rounded: (props: object) =>
      R.createElement(V, {...props, testID: 'down'}),
  }
})
jest.mock('#/components/Menu', () => {
  const {View, Text, Pressable} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const R = jest.requireActual<typeof import('react')>('react')
  return {
    Root: View,
    Outer: View,
    Group: View,
    ItemText: Text,
    Trigger: (p: {
      label: string
      children: (p: {props: typeof mockTriggerProps}) => React.ReactNode
    }) =>
      R.createElement(
        View,
        {accessibilityLabel: p.label},
        p.children({props: mockTriggerProps}),
      ),
    Item: (p: {
      label: string
      onPress: () => void
      children: React.ReactNode
    }) =>
      R.createElement(
        Pressable,
        {onPress: p.onPress, accessibilityLabel: p.label},
        p.children,
      ),
    ItemRadio: (p: {selected: boolean}) =>
      R.createElement(View, {
        testID: 'radio',
        accessibilityState: {selected: p.selected},
      }),
  }
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocalWrapper({children}: {children: React.ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
beforeEach(() => i18n.loadAndActivate({locale: 'en', messages: {}}))
it('preserves the latest auto-open callback, resets on false, and orders analytics, prompt and seen mutation', () => {
  mockEvents.length = 0
  const local = locales[0]
  const props = (
    autoOpen: boolean,
    status: 'good' | 'warning' | 'atRisk',
    name: string,
  ) => ({autoOpen, status, onAutoOpen: () => mockEvents.push(name)})
  const r = render(<Status {...props(true, 'good', 'first')} />, {
    wrapper: wrapper(local),
  })
  const events = () =>
    mockEvents.filter(x => !Array.isArray(x) || x[0] !== 'opts')
  const opened = (status: string, name: string) => [
    ['moderation:inbox:viewAccountStatus', {status}],
    'open',
    ['markSeen', {sections: ['accountStatus']}],
    name,
  ]
  expect(events()).toEqual(opened('good', 'first'))
  r.rerender(<Status {...props(true, 'warning', 'second')} />)
  expect(events()).toEqual(opened('good', 'first'))
  r.rerender(<Status {...props(false, 'warning', 'third')} />)
  r.rerender(<Status {...props(true, 'atRisk', 'fourth')} />)
  expect(events()).toEqual([
    ...opened('good', 'first'),
    ...opened('atRisk', 'fourth'),
  ])
  fireEvent.press(r.getByTestId('done'))
  expect(events().at(-1)).toBe('close')
  r.unmount()
})
it('uses independent current locale and real scheduled expiration for suspended account', () => {
  const local = locales[1]
  const expiresAt = '2026-04-04T05:06:07Z'
  const r = render(
    <Status
      status="good"
      enforcement={{state: 'suspended', expiresAt}}
      hasActiveStrikes
    />,
    {wrapper: wrapper(local)},
  )
  expect(r.getAllByTestId('exclamation')).toHaveLength(2)
  expect(r.queryByTestId('circleCheck')).toBeNull()
  expect(
    r.getByText(
      local.date(new Date(expiresAt), {
        dateStyle: 'medium',
        timeStyle: 'short',
      }),
      {exact: false},
    ),
  ).toBeTruthy()
  r.unmount()
})
it('spreads native trigger props once, displays selected radio and sends metric before calling filter setter', () => {
  mockEvents.length = 0
  const r = render(
    <Filter
      tab="account"
      filter="pending"
      setFilter={value => mockEvents.push(['set', value])}
    />,
    {wrapper: wrapper(locales[0])},
  )
  expect(mockEvents).toEqual(['spread style', 'spread testID'])
  r.getAllByTestId('radio').forEach((node, index) =>
    expect(node.props).toMatchObject({
      accessibilityState: {selected: index === 1},
    }),
  )
  fireEvent.press(r.getByTestId('trigger'))
  fireEvent.press(r.getByLabelText('Resolved'))
  expect(mockEvents).toEqual([
    'spread style',
    'spread testID',
    'trigger',
    ['moderation:inbox:filter', {tab: 'account', filter: 'resolved'}],
    ['set', 'resolved'],
  ])
  r.unmount()
})

it.each([
  {
    props: {
      status: 'warning',
      enforcement: {state: 'takendown'},
      hasActiveStrikes: true,
    },
    title: 'Your account has been suspended',
    description: 'Your account is suspended on Bluesky.',
  },
  {
    props: {status: 'atRisk', enforcement: {state: 'suspended'}},
    title: 'Your account is temporarily suspended',
    description: 'Your account is temporarily suspended on Bluesky.',
  },
  {
    props: {
      status: 'atRisk',
      enforcement: {state: 'none'},
      hasActiveStrikes: true,
    },
    title: 'Your account is at risk of permanent suspension',
    description: 'Your record now carries enough strikes',
  },
  {
    props: {status: 'atRisk', enforcement: {state: 'none'}},
    title: 'Your account is at risk of permanent suspension',
    description: 'Further violations of our Community Guidelines',
  },
  {
    props: {status: 'atRisk'},
    title: 'Your account may be suspended or at risk of suspension',
    description:
      'Your account may already be suspended or at risk of suspension.',
  },
  {
    props: {status: 'good', hasActiveStrikes: true},
    title: 'Your account is in good standing',
    description: 'There are no restrictions on your account.',
  },
  {
    props: {status: 'warning', hasActiveStrikes: true},
    title: 'Your account has strikes against it',
    description: 'strikes have been added to your record.',
  },
  {
    props: {status: 'warning'},
    title: 'Your account has moderation actions',
    description: 'We’ve taken action on your account.',
  },
] satisfies Array<{
  props: Parameters<typeof Status>[0]
  title: string
  description: string
}>)(
  'keeps title and description aligned for $title',
  ({props, title, description}) => {
    const result = render(<Status {...props} />, {wrapper: wrapper(locales[0])})
    expect(result.getAllByText(title)).toHaveLength(2)
    expect(result.getByText(description, {exact: false})).toBeTruthy()
    result.unmount()
  },
)
