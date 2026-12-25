import {type ComponentType, type ReactNode} from 'react'
import {Text} from 'react-native'
import {api} from '@bsky/sdk'
import {LABELS, type ModerationCause, ModerationUI} from '@bsky/sdk/moderation'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import * as actualPills from '#/components/Pills'
import {type app, type com} from '#/lexicons'
import {PostAlerts} from './PostAlerts'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockDetails = {open: jest.fn()}
const mockLabels = {open: jest.fn()}
const order: string[] = []
let mockAccount: {did: string} | null | undefined
let mockHover = false
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: '#123'},
    bg_contrast_50: {backgroundColor: '#234'},
    text_contrast_medium: {color: '#345'},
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
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/lib/moderation/useModerationCauseDescription', () => ({
  useModerationCauseDescription: (cause: actualPills.AppModerationCause) => {
    mockCapture('description', {cause})
    const source = cause.source
    return {
      icon: mockComponent('icon'),
      name: cause.type === 'label' ? cause.label.val : cause.type,
      description: 'Description',
      sourceType: source.type,
      sourceDid: source.type === 'labeler' ? source.did : undefined,
      sourceAvi: 'https://example.test/labeler.jpg',
    }
  },
}))
jest.mock('#/components/moderation/ModerationDetailsDialog', () => ({
  useModerationDetailsDialogControl: () => mockDetails,
  ModerationDetailsDialog: mockComponent('details'),
}))
jest.mock('#/components/moderation/LabelsOnMeDialog', () => ({
  useLabelsOnMeDialogControl: () => mockLabels,
  LabelsOnMeDialog: mockComponent('labels'),
}))
jest.mock('#/components/Button', () => ({
  Button: (props: {
    label: string
    disabled?: boolean
    onPress: (e: object) => void
    children: (p: {
      hovered: boolean
      pressed: boolean
      focused: boolean
    }) => ReactNode
  }) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    mockCapture('button', {
      label: props.label,
      disabled: props.disabled,
      onPress: props.onPress,
    })
    return createElement(
      View,
      {testID: props.label},
      props.children({hovered: mockHover, pressed: false, focused: false}),
    )
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: mockComponent('avatar'),
}))
jest.mock('#/components/icons/SvgIconRepost', () => ({
  RepostStrike_Stroke2_Corner0_Rounded: mockComponent('repost'),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
function captured(kind: string) {
  const found = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(found).toBeDefined()
  return found![1]
}
function buttons() {
  return mockCapture.mock.calls
    .filter(([kind]) => kind === 'button')
    .map(([, props]) => props.label)
}
const owner = 'did:plc:owner'
const labeler = 'did:plc:labeler'
const uri = 'at://did:plc:owner/app.bsky.feed.post/abc'
const indexedAt = '2020-01-01T00:00:00Z'
function label(
  val: string,
  src: com.atproto.label.defs.Label['src'] = labeler,
  labelUri: com.atproto.label.defs.Label['uri'] = uri,
): com.atproto.label.defs.Label {
  return {val, src, uri: labelUri, cts: indexedAt}
}
function cause(value: com.atproto.label.defs.Label): ModerationCause {
  return {
    type: 'label',
    source: {type: 'labeler', did: value.src},
    label: value,
    labelDef: LABELS.porn,
    target: 'content',
    setting: 'warn',
    behavior: {contentView: 'inform'},
    priority: 7,
    noOverride: false,
  }
}
function post(
  labels: com.atproto.label.defs.Label[],
): app.bsky.feed.defs.PostView {
  return {
    uri,
    cid: 'bafyreihdwdcefgh4dqkjv67uzcmw7ojee6xedzdetojuzjevtenxquvyku',
    author: {did: owner, handle: 'owner.test'},
    record: {text: 'Test'},
    indexedAt,
    labels,
  }
}
function localized(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function pressLast() {
  const event = {
    preventDefault: jest.fn(() => order.push('prevent')),
    stopPropagation: jest.fn(() => order.push('stop')),
  }
  act(() => {
    ;(captured('button').onPress as (e: typeof event) => void)(event)
  })
}
beforeEach(() => {
  jest.clearAllMocks()
  mockAccount = {did: owner}
  mockHover = false
  order.length = 0
  i18n.loadAndActivate({locale: 'en', messages: {}})
})
describe('pills', () => {
  const {Label, LabelBase, Row, FollowsYou, MutedOnlyReposts} = actualPills
  test('accessibility label, CTA, event order and original disabled/size/icon behavior', () => {
    mockHover = true
    const onPress = jest.fn(() => order.push('press'))
    const result = render(
      localized(
        <Row size="lg">
          <LabelBase
            label="Accessible pill"
            cta="Short"
            icon={<Text>Icon</Text>}
            size="lg"
            onPress={onPress}
          />
        </Row>,
      ),
    )
    expect(buttons()).toEqual(['Accessible pill'])
    expect(screen.getByText('Short')).toBeTruthy()
    expect(screen.getByText('Icon')).toBeTruthy()
    pressLast()
    expect(order).toEqual(['prevent', 'stop', 'press'])
    expect(onPress).toHaveBeenCalledTimes(1)
    result.unmount()
    render(localized(<MutedOnlyReposts size="lg" />))
    expect(captured('button')).toMatchObject({
      label: 'Reposts Hidden',
      disabled: true,
    })
    expect(captured('repost')).toMatchObject({width: 16, fill: '#345'})
    render(localized(<FollowsYou />))
    expect(screen.getByText('Follows you')).toBeTruthy()
  })
  test('actual cause object, labeler avatar vs platform icon and details opening', () => {
    const thirdParty = cause(label('sample'))
    const result = render(localized(<Label cause={thirdParty} size="lg" />))
    expect(captured('description').cause).toBe(thirdParty)
    expect(captured('details')).toMatchObject({
      control: mockDetails,
      modcause: thirdParty,
    })
    expect(captured('avatar')).toMatchObject({
      avatar: 'https://example.test/labeler.jpg',
      type: 'user',
      size: 16,
    })
    pressLast()
    expect(mockDetails.open).toHaveBeenCalledTimes(1)
    result.unmount()
    mockCapture.mockClear()
    const platform = cause(label('platform', api.moderation.did))
    render(localized(<Label cause={platform} disableDetailsDialog />))
    expect(captured('icon')).toMatchObject({width: 12, fill: '#345'})
    expect(captured('button').disabled).toBe(true)
    expect(mockCapture).not.toHaveBeenCalledWith('details', expect.anything())
  })
})
describe('alerts', () => {
  const Alerts = PostAlerts
  test('expanded own-post dedupes alerts/informs separately and excludes already shown or hidden labels', () => {
    const shown = label('shown'),
      blurred = label('blurred'),
      sameNameDifferentUri = label(
        'shown',
        labeler,
        'at://did:plc:owner/app.bsky.feed.post/other',
      ),
      otherBot = label('bot')
    const ui = new ModerationUI()
    const alert = cause(shown),
      inform = cause(label('inform'))
    ui.alerts.push(alert, {...alert})
    ui.informs.push(inform, {...inform})
    ui.blurs.push(cause(blurred))
    const custom = {
      type: 'reply-hidden',
      source: {type: 'user', did: owner},
      priority: 6,
    } satisfies actualPills.AppModerationCause
    const subject = post([
      label('!hide'),
      label('bot', owner),
      shown,
      blurred,
      sameNameDifferentUri,
      otherBot,
    ])
    render(
      localized(
        <Alerts
          post={subject}
          modui={ui}
          view="expanded"
          additionalCauses={[custom]}
        />,
      ),
    )
    expect(buttons()).toEqual([
      'shown',
      'inform',
      'reply-hidden',
      '2 labels applied to your post',
    ])
    expect(screen.getByText('+2')).toBeTruthy()
    const props = captured('labels')
    expect(props.labels).toEqual([sameNameDifferentUri, otherBot])
    expect((props.labels as unknown[])[0]).toBe(sameNameDifferentUri)
    expect((props.labels as unknown[])[1]).toBe(otherBot)
    expect(props.control).toBe(mockLabels)
    expect(props.type).toBe('content')
    pressLast()
    expect(mockLabels.open).toHaveBeenCalledTimes(1)
  })
  test('standalone own-label pill spells out count; compact and other-author views remain empty', () => {
    const subject = post([label('unshown')])
    const result = render(
      localized(
        <Alerts post={subject} modui={new ModerationUI()} view="expanded" />,
      ),
    )
    expect(buttons()).toEqual(['1 label applied to your post'])
    expect(screen.getByText('1 label applied')).toBeTruthy()
    result.unmount()
    mockCapture.mockClear()
    const compact = render(
      localized(<Alerts post={subject} modui={new ModerationUI()} />),
    )
    expect(compact.toJSON()).toBeNull()
    compact.unmount()
    mockAccount = null
    const other = render(
      localized(
        <Alerts post={subject} modui={new ModerationUI()} view="expanded" />,
      ),
    )
    expect(other.toJSON()).toBeNull()
    expect(buttons()).toEqual([])
  })
  test('compact standard alerts persist with exact cause even without owning post', () => {
    const ui = new ModerationUI()
    const muted = {
      type: 'muted',
      source: {type: 'user'},
      priority: 6,
    } satisfies ModerationCause
    ui.informs.push(muted)
    render(localized(<Alerts modui={ui} additionalCauses={[]} />))
    expect(buttons()).toEqual(['muted'])
    expect(captured('description').cause).toBe(muted)
    expect(mockCapture).not.toHaveBeenCalledWith('labels', expect.anything())
  })
})

describe('independent provider', () => {
  const Alerts = PostAlerts
  test('uses the provider plural catalog rather than the global locale', () => {
    const local = setupI18n({locale: 'de', messages: {de}})
    const translated = local._.bind(local)
    const expectedLabel = translated('9WVWJP', {0: 1})
    const expectedCta = translated('9iYtvw', {0: 1})
    expect(expectedLabel).not.toBe('1 label applied to your post')
    render(
      <I18nProvider i18n={local}>
        <Alerts
          post={post([label('unshown')])}
          modui={new ModerationUI()}
          view="expanded"
        />
      </I18nProvider>,
    )
    expect(buttons()).toEqual([expectedLabel])
    expect(screen.getByText(expectedCta)).toBeTruthy()
  })
})
