import {type ComponentType, type ReactNode} from 'react'
import {
  type InterpretedLabelValueDefinition,
  type LabelPreference,
  LABELS,
  type ModerationCause,
  ModerationDecision,
} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import * as actualPreference from './LabelPreference'
import {ProfileHeaderAlerts as actualAlerts} from './ProfileHeaderAlerts'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockMutate = jest.fn()
let mockGtPhone = true
const labelerDid = 'did:plc:labels'
const otherDid = 'did:plc:other'
const profile = {did: 'did:plc:owner', handle: 'owner.test'} as const
const mockStrings = {
  porn: {name: 'Adult labels', description: 'Adult definition'},
}
function preferences(
  labels: Record<string, LabelPreference | null> = {},
  labelers: {
    did: string
    labels: Record<string, LabelPreference | null>
  }[] = [],
  adultContentEnabled = true,
) {
  return {moderationPrefs: {labels, labelers, adultContentEnabled}}
}
let mockPreferences: ReturnType<typeof preferences> | undefined
let mockVariables: {visibility?: LabelPreference | null} | undefined
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#345'},
    text_contrast_high: {color: '#456'},
    text_contrast_low: {color: '#567'},
    border_contrast_low: {borderColor: '#678'},
  },
}
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(View, {testID: kind}, props.children)
  }
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtPhone: mockGtPhone}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockPreferences}),
  usePreferencesSetContentLabelMutation: () => ({
    mutate: mockMutate,
    variables: mockVariables,
  }),
}))
jest.mock('#/lib/moderation/useGlobalLabelStrings', () => ({
  useGlobalLabelStrings: () => mockStrings,
}))
jest.mock('#/components/forms/ToggleButton', () => {
  const Group = mockComponent('group')
  const Button = mockComponent('toggle')
  const ButtonText =
    jest.requireActual<typeof import('react-native')>('react-native').Text
  return {
    Group,
    Button,
    ButtonText,
    GroupView$make: Group,
    ButtonView$make: Button,
    TextView$make: ButtonText,
  }
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Link', () => ({InlineLinkText: mockComponent('link')}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: mockComponent('info'),
}))
jest.mock('#/components/Pills', () => ({
  Row: mockComponent('row'),
  Label: mockComponent('pill'),
  MutedOnlyReposts: mockComponent('reposts'),
}))
function last(kind: string) {
  const result = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(result).toBeDefined()
  return result![1]
}
function captured(kind: string) {
  return mockCapture.mock.calls
    .filter(([name]) => name === kind)
    .map(([, props]) => props)
}
function wrapped(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function change(values: string[]) {
  act(() => (last('group').onChange as (values: string[]) => void)(values))
}
const custom: InterpretedLabelValueDefinition = {
  ...LABELS.porn,
  identifier: 'custom',
  definedBy: labelerDid,
  flags: [],
  defaultSetting: 'ignore',
  locales: [
    {lang: 'en', name: 'Custom rule', description: 'Custom explanation'},
  ],
}
function cause(
  val: keyof typeof LABELS,
  mode: 'alert' | 'inform',
  src: `did:${string}:${string}` = labelerDid,
): ModerationCause {
  return {
    type: 'label',
    source: {type: 'labeler', did: src},
    label: {val, src, uri: 'did:plc:owner', cts: '2020-01-01T00:00:00Z'},
    labelDef: LABELS[val],
    target: 'account',
    setting: 'warn',
    behavior: {profileView: mode},
    priority: 7,
    noOverride: false,
  }
}
beforeEach(() => {
  jest.clearAllMocks()
  mockPreferences = undefined
  mockVariables = undefined
  mockGtPhone = true
  i18n.loadAndActivate({locale: 'en', messages: {}})
})
describe('label preferences and profile header alerts', () => {
  const Preference = actualPreference,
    Alerts = actualAlerts
  it('global defaults, saved and optimistic preference precedence with exact unscoped mutation', () => {
    const {GlobalLabelPreference: Global} = Preference
    const a = render(wrapped(<Global labelDefinition={LABELS.porn} />))
    expect(last('group').values).toEqual(['warn'])
    expect(screen.getByText('Adult labels')).toBeTruthy()
    expect(last('group').label).toBe(
      'Configure content filtering setting for category: adult labels',
    )
    a.unmount()
    mockPreferences = preferences({porn: 'hide'})
    const b = render(wrapped(<Global labelDefinition={LABELS.porn} />))
    expect(last('group').values).toEqual(['hide'])
    b.unmount()
    mockVariables = {visibility: 'ignore'}
    render(wrapped(<Global labelDefinition={LABELS.porn} disabled />))
    expect(last('group').values).toEqual(['ignore'])
    expect(last('group').disabled).toBe(true)
    expect(
      captured('toggle')
        .map(p => p.name)
        .slice(-3),
    ).toEqual(['ignore', 'warn', 'hide'])
    change(['hide'])
    expect(mockMutate).toHaveBeenLastCalledWith({
      label: 'porn',
      visibility: 'hide',
      labelerDid: undefined,
    })
    change([])
    expect(mockMutate).toHaveBeenLastCalledWith({
      label: 'porn',
      visibility: undefined,
      labelerDid: undefined,
    })
  })
  it('unknown global labels use fallback and nullish values fall through, empty button labels omitted', () => {
    const {GlobalLabelPreference: Global, Buttons} = Preference
    mockPreferences = preferences({unknown: null})
    mockVariables = {visibility: null}
    const a = render(
      wrapped(
        <Global labelDefinition={{...LABELS.porn, identifier: 'unknown'}} />,
      ),
    )
    expect(screen.getByText('unknown')).toBeTruthy()
    expect(screen.getByText('Labeled "unknown"')).toBeTruthy()
    expect(last('group').values).toEqual(['warn'])
    a.unmount()
    mockCapture.mockClear()
    render(
      wrapped(
        <Buttons
          name="x"
          values={[]}
          onChange={mockMutate}
          ignoreLabel=""
          hideLabel="Hide"
        />,
      ),
    )
    expect(captured('toggle').map(p => p.name)).toEqual(['hide'])
  })
  it('labeler scope and default/optimistic precedence, preserves mutation scope and unavailable warn choice', () => {
    const {LabelerLabelPreference: Labeler} = Preference
    const a = render(
      wrapped(<Labeler labelDefinition={custom} labelerDid={labelerDid} />),
    )
    expect(last('group').values).toEqual(['ignore'])
    expect(screen.getByText('Custom rule')).toBeTruthy()
    a.unmount()
    mockPreferences = preferences({custom: 'ignore'}, [
      {did: otherDid, labels: {custom: 'ignore'}},
      {did: labelerDid, labels: {custom: 'warn'}},
    ])
    const b = render(
      wrapped(
        <Labeler
          labelDefinition={{...custom, blurs: 'none', severity: 'none'}}
          labelerDid={labelerDid}
        />,
      ),
    )
    expect(last('group').values).toEqual(['warn'])
    expect(
      captured('toggle')
        .map(p => p.name)
        .slice(-2),
    ).toEqual(['ignore', 'hide'])
    change(['hide'])
    expect(mockMutate).toHaveBeenLastCalledWith({
      label: 'custom',
      visibility: 'hide',
      labelerDid,
    })
    b.unmount()
    mockVariables = {visibility: 'hide'}
    render(
      wrapped(<Labeler labelDefinition={custom} labelerDid={labelerDid} />),
    )
    expect(last('group').values).toEqual(['hide'])
  })
  it('global labeler and adult disabled notices honor phone/desktop and disabled settings', () => {
    const {LabelerLabelPreference: Labeler} = Preference
    mockPreferences = preferences({porn: 'warn'}, [], false)
    const a = render(
      wrapped(
        <Labeler labelDefinition={LABELS.porn} labelerDid={labelerDid} />,
      ),
    )
    expect(screen.getByText('Adult content is disabled.')).toBeTruthy()
    expect(screen.getByText('Hide')).toBeTruthy()
    expect(screen.queryByTestId('group')).toBeNull()
    a.unmount()
    mockPreferences = preferences({porn: 'ignore'})
    mockGtPhone = false
    const b = render(
      wrapped(
        <Labeler labelDefinition={LABELS.porn} labelerDid={labelerDid} />,
      ),
    )
    expect(last('link').to).toBe('/moderation')
    expect(last('link').label).toBe('moderation settings')
    expect(screen.queryByText('Off')).toBeNull()
    expect(screen.queryByTestId('group')).toBeNull()
    b.unmount()
    mockGtPhone = true
    const c = render(
      wrapped(
        <Labeler labelDefinition={LABELS.porn} labelerDid={labelerDid} />,
      ),
    )
    expect(screen.getByText('Off')).toBeTruthy()
    c.unmount()
    render(
      wrapped(
        <Labeler labelDefinition={custom} labelerDid={labelerDid} disabled />,
      ),
    )
    expect(screen.queryByTestId('group')).toBeNull()
  })
  it('profile alerts preserve ordered deduplicated SDK causes and separate muted-only-reposts pill', () => {
    const empty = new ModerationDecision()
    const a = render(wrapped(<Alerts moderation={empty} profile={profile} />))
    expect(screen.queryByTestId('row')).toBeNull()
    a.unmount()
    const decision = new ModerationDecision()
    const alert = cause('porn', 'alert'),
      duplicate = cause('porn', 'alert'),
      inform = cause('sexual', 'inform'),
      other = cause('porn', 'alert', otherDid)
    decision.causes.push(alert, duplicate, inform, other)
    const style = {marginTop: 8}
    render(
      wrapped(
        <Alerts
          moderation={decision}
          profile={{...profile, viewer: {mutedOnlyReposts: true}}}
          style={style}
        />,
      ),
    )
    expect(last('row').style).toBe(style)
    expect(last('row').size).toBe('lg')
    const pills = captured('pill')
    expect(pills.map(p => p.cause)).toEqual([alert, other, inform])
    expect(pills[0].cause).toBe(alert)
    expect(pills.every(p => p.size === 'lg')).toBe(true)
    expect(last('reposts').size).toBe('lg')
  })
  it('preserves absent repost child alongside real moderation alerts and uses global fallback when labeler DID is absent', () => {
    const decision = new ModerationDecision()
    const alert = cause('porn', 'alert')
    decision.causes.push(alert)
    const a = render(
      wrapped(<Alerts moderation={decision} profile={profile} />),
    )
    const children = last('row').children
    expect(Array.isArray(children) && children[2]).toBeUndefined()
    a.unmount()
    const {LabelerLabelPreference: Labeler} = Preference
    mockPreferences = preferences({custom: 'warn'})
    render(wrapped(<Labeler labelDefinition={custom} />))
    expect(last('group').values).toEqual(['warn'])
    change(['hide'])
    expect(mockMutate).toHaveBeenLastCalledWith({
      label: 'custom',
      visibility: 'hide',
      labelerDid: undefined,
    })
  })
  it('muted-only-reposts can show independently with no SDK alert', () => {
    render(
      wrapped(
        <Alerts
          moderation={new ModerationDecision()}
          profile={{...profile, viewer: {mutedOnlyReposts: true}}}
        />,
      ),
    )
    expect(screen.getByTestId('row')).toBeTruthy()
    expect(screen.getByTestId('reposts')).toBeTruthy()
    expect(captured('pill')).toEqual([])
  })
})
