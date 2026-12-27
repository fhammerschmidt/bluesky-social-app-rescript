import {type ComponentType, type ReactNode} from 'react'
import {Text} from 'react-native'
import {LABELS, type ModerationCause, ModerationUI} from '@bsky/sdk/moderation'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {type com} from '#/lexicons'
import {ContentHider} from './ContentHider'
import * as actualHider from './Hider'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockOpen = jest.fn()
const mockControl = {open: mockOpen, close: jest.fn()}
const mockLinear = {opaque: Symbol('LinearTransition')}
const mockFade = {opaque: Symbol('FadeIn')}
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: '#123'},
    bg_contrast_50: {backgroundColor: '#234'},
    text_contrast_medium: {color: '#345'},
    text_contrast_high: {color: '#456'},
    text_link: {color: '#567'},
  },
}
let mockNative = true
let mockGtMobile = true
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(
      View,
      {testID: typeof props.testID === 'string' ? props.testID : kind},
      props.children,
    )
  }
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtMobile: mockGtMobile}),
  native: (value: unknown) => (mockNative ? value : undefined),
  web: (value: unknown) => (mockNative ? undefined : value),
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLabelDefinitions: () => ({labelDefs: {}}),
}))
jest.mock('#/lib/moderation/useModerationCauseDescription', () => ({
  useModerationCauseDescription: (cause: ModerationCause | undefined) => {
    mockCapture('description', {cause})
    const source = cause?.source
    return {
      icon: mockComponent('icon'),
      name: 'Content warning',
      description: 'Description',
      source: cause?.type === 'label' ? 'Example labeler' : undefined,
      sourceType: source?.type,
      isSubjectAccount:
        cause?.type === 'label' && cause.label.uri.startsWith('did:'),
    }
  },
}))
jest.mock('#/components/moderation/ModerationDetailsDialog', () => {
  const ModerationDetailsDialog = mockComponent('details')
  return {
    ModerationDetailsDialog,
    make: ModerationDetailsDialog,
    useModerationDetailsDialogControl: () => mockControl,
  }
})
jest.mock('#/components/Button', () => ({
  Button: (props: {
    label: string
    style?: unknown
    accessibilityHint?: string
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
      style: props.style,
      accessibilityHint: props.accessibilityHint,
      onPress: props.onPress,
    })
    return createElement(
      View,
      {testID: props.label},
      props.children({hovered: true, pressed: false, focused: false}),
    )
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {View: mockComponent('animated')},
  get LinearTransition() {
    return mockLinear
  },
  get FadeIn() {
    return mockFade
  },
}))
function captured(
  kind: string,
  predicate: (props: Captured) => boolean = () => true,
) {
  const found = mockCapture.mock.calls
    .filter(([name, props]) => name === kind && predicate(props))
    .at(-1)
  expect(found).toBeDefined()
  return found![1]
}
const owner = 'did:plc:owner',
  labeler = 'did:plc:labels'
const recordUri = 'at://did:plc:owner/app.bsky.feed.post/abc'
function cause(
  val: keyof typeof LABELS,
  source: 'user' | 'labeler' = 'user',
  uri: com.atproto.label.defs.Label['uri'] = recordUri,
): ModerationCause {
  const label = {
    val,
    src: source === 'user' ? owner : labeler,
    uri,
    cts: '2020-01-01T00:00:00Z',
  } satisfies com.atproto.label.defs.Label
  return {
    type: 'label',
    source:
      source === 'user' ? {type: 'user'} : {type: 'labeler', did: labeler},
    label,
    labelDef: LABELS[val],
    target: 'content',
    setting: 'warn',
    behavior: {contentView: 'blur'},
    priority: 7,
    noOverride: false,
  }
}
function ui(blurs: ModerationCause[] = [], noOverride = false) {
  const value = new ModerationUI()
  value.blurs.push(...blurs)
  value.noOverride = noOverride
  return value
}
function wrapped(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function press(label: string) {
  const order: string[] = []
  const event = {
    preventDefault: () => order.push('prevent'),
    stopPropagation: () => order.push('stop'),
  }
  act(() => {
    ;(
      captured('button', props => props.label === label).onPress as (
        e: typeof event,
      ) => void
    )(event)
  })
  expect(order).toEqual(['prevent', 'stop'])
}
beforeEach(() => {
  jest.clearAllMocks()
  mockNative = true
  mockGtMobile = true
  i18n.loadAndActivate({locale: 'en', messages: {}})
})
describe('hider context', () => {
  const Hider = actualHider
  test('preserves empty default, false initial semantics and raw cause/meta; override gates all mask changes', () => {
    let latest!: ReturnType<typeof actualHider.useHider>
    function Capture() {
      latest = Hider.useHider()
      return null
    }
    const outside = render(wrapped(<Capture />))
    expect(Object.keys(latest)).toEqual([])
    outside.unmount()
    const blocked = cause('!no-unauthenticated')
    const state = ui([blocked], true)
    const result = render(
      wrapped(
        <Hider.Outer modui={state}>
          <Capture />
          <Hider.Content>
            <Text>visible</Text>
          </Hider.Content>
          <Hider.Mask>
            <Text>mask</Text>
          </Hider.Mask>
        </Hider.Outer>,
      ),
    )
    expect(latest.meta).toEqual({isNoPwi: true, allowOverride: false})
    expect(latest.isContentVisible).toBe(false)
    expect(captured('details').modcause).toBe(blocked)
    expect(screen.getByText('mask')).toBeTruthy()
    act(() => {
      latest.setIsContentVisible(true)
    })
    expect(screen.queryByText('visible')).toBeNull()
    act(() => {
      latest.showInfoDialog()
    })
    expect(mockOpen).toHaveBeenCalledTimes(1)
    result.rerender(
      wrapped(
        <Hider.Outer modui={state} allowOverride>
          <Capture />
          <Hider.Content>
            <Text>visible</Text>
          </Hider.Content>
          <Hider.Mask>
            <Text>mask</Text>
          </Hider.Mask>
        </Hider.Outer>,
      ),
    )
    act(() => {
      latest.setIsContentVisible(true)
    })
    expect(screen.getByText('visible')).toBeTruthy()
    expect(screen.queryByText('mask')).toBeNull()
    result.unmount()
    render(
      wrapped(
        <Hider.Outer modui={undefined} isContentVisibleInitialState={false}>
          <Capture />
        </Hider.Outer>,
      ),
    )
    expect(latest.isContentVisible).toBe(true)
    expect(latest.meta).toEqual({isNoPwi: false, allowOverride: true})
  })
})
describe('content hider', () => {
  const Hider = ContentHider
  test('no blur and ignored mute invoke inactive render prop and retain raw style', () => {
    const style = {padding: 7}
    const renderChild = jest.fn(() => <Text>media</Text>)
    const result = render(
      wrapped(
        <Hider testID="inactive" modui={undefined} style={style}>
          {renderChild}
        </Hider>,
      ),
    )
    expect(renderChild).toHaveBeenCalledWith({active: false})
    expect(screen.getByText('media')).toBeTruthy()
    expect(screen.getByTestId('inactive').props.style).toBe(style)
    const muted = {
      type: 'muted',
      source: {type: 'user'},
      priority: 6,
    } satisfies ModerationCause
    const mute = ui([muted])
    mute.filters.push(muted)
    result.rerender(
      wrapped(
        <Hider modui={mute} ignoreMute>
          {renderChild}
        </Hider>,
      ),
    )
    expect(renderChild).toHaveBeenLastCalledWith({active: false})
    expect(mockCapture).not.toHaveBeenCalledWith('details', expect.anything())
  })
  test('self-label grouping and native transition identity; override show/hide and event order', () => {
    const state = ui([
      cause('porn'),
      cause('sexual'),
      cause('nudity'),
      cause('graphic-media'),
      cause('gore'),
    ])
    const style = {padding: 7},
      activeStyle = {paddingBottom: 3},
      childStyle = {margin: 2}
    const renderChild = jest.fn(() => <Text>secret media</Text>)
    render(
      wrapped(
        <Hider
          modui={state}
          testID="active"
          style={style}
          activeStyle={activeStyle}
          childContainerStyle={childStyle}>
          {renderChild}
        </Hider>,
      ),
    )
    expect(renderChild).toHaveBeenCalledWith({active: true})
    expect(captured('details').modcause).toBe(state.blurs[0])
    expect(screen.getByText('Adult Content, Graphic Media')).toBeTruthy()
    expect(screen.queryByText('secret media')).toBeNull()
    expect(
      captured('animated', props => props.layout === mockLinear).testID,
    ).toBe('active')
    expect(
      captured('animated', props => props.layout === mockLinear).style,
    ).toEqual([{overflow_hidden: true}, [style, activeStyle]])
    expect(
      captured('button', props => props.label === 'Content warning')
        .accessibilityHint,
    ).toBe('Shows the content')
    press('Content warning')
    expect(screen.getByText('secret media')).toBeTruthy()
    expect(
      captured('animated', props => props.entering === mockFade).style,
    ).toBe(childStyle)
    expect(
      captured('button', props => props.label === 'Content warning')
        .accessibilityHint,
    ).toBe('Hides the content')
    expect(mockOpen).not.toHaveBeenCalled()
    press('Content warning')
    expect(screen.queryByText('secret media')).toBeNull()
  })
  test('noOverride stays masked and opens details; web transition undefined and account suffix', () => {
    mockNative = false
    const state = ui([cause('!warn', 'labeler', owner)], true)
    render(
      wrapped(
        <Hider modui={state}>
          <Text>restricted</Text>
        </Hider>,
      ),
    )
    expect(screen.getByText('Content warning (Account)')).toBeTruthy()
    const host = captured('animated')
    expect(Object.prototype.hasOwnProperty.call(host, 'layout')).toBe(true)
    expect(host.layout).toBeUndefined()
    expect(screen.queryByText('restricted')).toBeNull()
    expect(
      captured('button', props => props.label === 'Content warning')
        .accessibilityHint,
    ).toBe('Learn more about the moderation applied to this content')
    press('Content warning')
    expect(mockOpen).toHaveBeenCalledTimes(1)
    expect(screen.queryByText('restricted')).toBeNull()
    press('Learn more about the moderation applied to this content')
    expect(mockOpen).toHaveBeenCalledTimes(2)
  })
})
