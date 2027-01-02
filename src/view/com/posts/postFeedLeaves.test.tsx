import {
  createElement as mockCreateElement,
  isValidElement,
  type ReactNode,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {LoadMoreRetryBtn} from '#/view/com/util/LoadMoreRetryBtn'
import {RepliesFeedLimited} from '#/components/feeds/RepliesFeedLimited'
import {PostFeedSkeleton} from '#/components/PostFeedSkeleton'
import {GapRow} from '#/features/followingV2/home/GapRow'
import {gapRowStatusAfterFill} from '#/features/followingV2/home/gapRowStatus'
import {type GapFillOutcome} from '#/features/followingV2/home/queries/postFeed'
import {ShowLessFollowup} from './ShowLessFollowup'

const mockTheme = {
  atoms: {
    border_contrast_low: {borderColor: 'low'},
    text_contrast_medium: {color: 'medium'},
    text_contrast_low: {color: 'low'},
    text_link: {color: 'link'},
    bg_contrast_25: {backgroundColor: 'bg25'},
    bg: {backgroundColor: 'bg'},
  },
}
const mockPalette = {textLight: {color: 'palette-light'}}
const mockSkeleton = jest.fn(
  (_kind: string, _props: Record<string, unknown>) => {},
)
const mockIcon = jest.fn((_kind: string, _props: Record<string, unknown>) => {})
const mockEmpty = jest.fn((_props: Record<string, unknown>) => {})
const mockRetry = jest.fn((_props: Record<string, unknown>) => {})
type GapButtonProps = {
  testID: string
  label: string
  accessibilityHint: string
  'aria-busy': boolean
  disabled: boolean
  onPress: () => void
  style: unknown
  children: (p: {
    hovered: boolean
    pressed: boolean
    focused: boolean
  }) => ReactNode
}
let mockGapButton: GapButtonProps | undefined
let mockInteraction = {hovered: true, pressed: false, focused: false}
const mockHover = jest.fn((_props: Record<string, unknown>) => {})
const mockLoader = jest.fn((_props: Record<string, unknown>) => {})

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/lib/hooks/usePalette', () => ({usePalette: () => mockPalette}))
jest.mock('#/components/Skeleton', () => {
  const component =
    (kind: string) =>
    (props: Record<string, unknown> & {children?: ReactNode}) => {
      mockSkeleton(kind, props)
      return mockCreateElement(MockView, {testID: kind}, props.children)
    }
  const components = {
    Row: component('row'),
    Col: component('column'),
    Text: component('line'),
    Block: component('block'),
    Circle: component('circle'),
  }
  return {
    ...components,
    RowView$make: components.Row,
    Column$make: components.Col,
    TextLine$make: components.Text,
    Box$make: components.Block,
    Round$make: components.Circle,
  }
})
jest.mock('#/components/PostControls/PostControls', () => ({
  PostControlsSkeleton: () =>
    mockCreateElement(MockView, {testID: 'post-controls'}),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children, style}: {children: ReactNode; style: object}) =>
    mockCreateElement(MockText, {style}, children),
}))
jest.mock('#/view/com/util/text/Text', () => ({
  Text: ({children, style}: {children: ReactNode; style: object}) =>
    mockCreateElement(MockText, {style}, children),
}))
jest.mock('#/components/icons/SvgIconCircleCheck', () => ({
  CircleCheck_Stroke2_Corner0_Rounded: (props: Record<string, unknown>) => {
    mockIcon('check', props)
    return mockCreateElement(MockView, {testID: 'check'})
  },
}))
jest.mock('#/components/icons/SvgIconArrowRotate', () => ({
  ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded: (
    props: Record<string, unknown>,
  ) => {
    mockIcon('retry', props)
    return mockCreateElement(MockView, {testID: 'retry-icon'})
  },
}))
jest.mock('#/components/icons/SvgIconMessage', () => ({
  Message_Stroke1_Corner0_Rounded_Filled: () => null,
}))
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = (props: Record<string, unknown>) => {
    'use no memo'
    mockEmpty(props)
    return mockCreateElement(
      MockText,
      {testID: props.testID as string},
      props.message as string,
    )
  }
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/forms/LegacyFormButton', () => ({
  Button: (props: Record<string, unknown> & {children: ReactNode}) => {
    mockRetry(props)
    return mockCreateElement(MockView, {testID: 'retry-button'}, props.children)
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (props: GapButtonProps) => {
    mockGapButton = props
    return mockCreateElement(
      MockView,
      {testID: props.testID},
      props.children(mockInteraction),
    )
  },
}))
jest.mock('#/components/SubtleHover', () => {
  const hover = (props: Record<string, unknown>) => {
    mockHover(props)
    return mockCreateElement(MockView, {testID: 'hover'})
  }
  return {SubtleHover: hover, make: hover}
})
jest.mock('#/components/Loader', () => ({
  Loader: (props: Record<string, unknown>) => {
    mockLoader(props)
    return mockCreateElement(MockView, {testID: 'loader'})
  },
}))

const i18n = setupI18n({
  locale: 'de',
  messages: {
    de: {
      XmAXuG: 'Danke DE',
      sN17iq: 'Keine weiteren DE',
      'yg/WXE': 'Keine DE',
      '9wPDcg': 'Lädt DE',
      E5dIgP: 'Fehler DE',
      'yZT+LT': 'Mehr DE',
      '3Rlvw9': 'Lädt die fehlenden DE',
    },
  },
})
const wrap = (children: ReactNode) =>
  mockCreateElement(I18nProvider, {i18n}, children)
const gapButton = () => {
  if (!mockGapButton) throw Error('missing gap button')
  return mockGapButton
}
beforeEach(() => {
  jest.clearAllMocks()
  mockGapButton = undefined
  mockInteraction = {hovered: true, pressed: false, focused: false}
})

test('ten post skeleton rows preserve widths, avatar and image layout', () => {
  const m = render(mockCreateElement(PostFeedSkeleton))
  expect(m.getAllByTestId('post-controls')).toHaveLength(10)
  const rendered = mockSkeleton.mock.calls.length
  m.rerender(mockCreateElement(PostFeedSkeleton))
  expect(mockSkeleton).toHaveBeenCalledTimes(rendered)
  const shapes = [
    ['25%', '30%', '100%', '100%', '55%'],
    ['35%', '25%', '90%', '45%'],
    ['20%', '35%', '70%'],
    ['30%', '30%', '100%', '75%'],
  ]
  const expected = Array.from({length: 10}, (_, i) => shapes[i % 4]).flat()
  const lines = mockSkeleton.mock.calls
    .filter(([kind]) => kind === 'line')
    .map(([, props]) => props.style)
  expect(lines).toStrictEqual(expected.map(width => [{text_md: true}, {width}]))
  expect(
    mockSkeleton.mock.calls
      .filter(([kind]) => kind === 'circle')
      .map(([, props]) => props),
  ).toEqual(Array.from({length: 10}, () => ({size: 42})))
  const blocks = mockSkeleton.mock.calls
    .filter(([kind]) => kind === 'block')
    .map(([, props]) => props)
  expect(blocks).toEqual(
    Array.from({length: 3}, () => ({
      blend: true,
      style: [{mt_xs: true}, {w_full: true}, {aspectRatio: 16 / 9}],
    })),
  )
  const mainColumns = mockSkeleton.mock.calls.filter(
    ([kind, props]) =>
      kind === 'column' &&
      Array.isArray(props.children) &&
      props.children.length === 4,
  )
  expect(mainColumns).toHaveLength(10)
  mainColumns.forEach(([, props], index) => {
    const children = props.children as unknown[]
    if (index % 4 === 1) expect(isValidElement(children[2])).toBe(true)
    else expect(children[2]).toBeUndefined()
  })
})

test.each([undefined, false, true])(
  'replies limit selects the existing local translation for hasPosts=%s',
  hasPosts => {
    const m = render(
      wrap(
        mockCreateElement(
          RepliesFeedLimited,
          hasPosts === undefined ? {} : {hasPosts},
        ),
      ),
    )
    expect(
      m.getByText(hasPosts ? 'Keine weiteren DE' : 'Keine DE'),
    ).toBeTruthy()
    const props = mockEmpty.mock.calls[0][0]
    expect(props.testID).toBe('repliesPageFillLimit')
    expect(props.message).toBe(hasPosts ? 'Keine weiteren DE' : 'Keine DE')
    expect(typeof props.icon).toBe('function')
  },
)

test('show-less feedback preserves native style and provider translation', () => {
  const m = render(wrap(mockCreateElement(ShowLessFollowup)))
  expect(m.getByText('Danke DE')).toBeTruthy()
  expect(mockIcon.mock.calls).toEqual([
    ['check', {style: [{color: 'low'}], size: 'sm'}],
  ])
})

test('legacy retry button passes the exact handler and original StyleSheet values', () => {
  const onPress = jest.fn()
  const m = render(
    mockCreateElement(LoadMoreRetryBtn, {label: 'Retry', onPress}),
  )
  expect(m.getByText('Retry')).toBeTruthy()
  const raw = mockRetry.mock.calls[0][0]
  expect(raw.onPress).toBe(onPress)
  expect(raw.type).toBe('default-light')
  expect(raw.style).toEqual({
    flexDirection: 'row',
    gap: 14,
    alignItems: 'center',
    borderRadius: 0,
    marginTop: 1,
    paddingVertical: 12,
    paddingHorizontal: 20,
  })
  expect(mockIcon.mock.calls).toEqual([
    ['retry', {width: 18, style: {color: 'palette-light'}}],
  ])
})

const deferred = () => {
  let resolve!: (outcome: GapFillOutcome) => void
  const promise = new Promise<GapFillOutcome>(r => {
    resolve = r
  })
  return {promise, resolve}
}
const snapshot = (m: ReturnType<typeof render>) => {
  const props = gapButton()
  return {
    label: props.label,
    hint: props.accessibilityHint,
    busy: props['aria-busy'],
    disabled: props.disabled,
    style: props.style,
    hover: mockHover.mock.calls.at(-1),
    loader: m.queryByTestId('loader') !== null,
  }
}

const gapCases = (['filled', 'failed', 'superseded'] as const).flatMap(
  outcome =>
    [undefined, false, true].flatMap(hideTopBorder =>
      [
        {hovered: true, pressed: false, focused: false},
        {hovered: false, pressed: true, focused: false},
        {hovered: false, pressed: false, focused: false},
      ].map(interaction => ({outcome, hideTopBorder, interaction})),
    ),
)
test.each(gapCases)(
  'gap $outcome border=$hideTopBorder preserves async fill state and persistent host',
  async ({outcome, hideTopBorder, interaction}) => {
    mockInteraction = interaction
    const pending = deferred(),
      next = deferred(),
      onFill = jest
        .fn(() => pending.promise)
        .mockImplementationOnce(() => pending.promise)
        .mockImplementationOnce(() => next.promise)
    const props = {
      isOpen: true,
      onFill,
      ...(hideTopBorder === undefined ? {} : {hideTopBorder}),
    }
    const m = render(wrap(mockCreateElement(GapRow, props)))
    const root = m
      .UNSAFE_getAllByType(MockView)
      .find(v => v.props.collapsable === false)
    expect(root).toBeTruthy()
    const initial = snapshot(m)
    expect(initial.label).toBe('Mehr DE')
    expect(initial.hint).toBe('Lädt die fehlenden DE')
    expect(initial.hover?.[0]).toStrictEqual({
      hover: interaction.hovered || interaction.pressed,
      native: true,
    })
    expect((initial.style as unknown[])[3]).toStrictEqual(
      hideTopBorder ? false : {border_t: true},
    )
    act(() => {
      expect(gapButton().onPress()).toBeUndefined()
    })
    const filling = snapshot(m)
    expect(filling).toMatchObject({
      label: 'Lädt DE',
      busy: true,
      disabled: true,
      loader: true,
    })
    expect(filling.hover?.[0]).toStrictEqual({hover: false, native: true})
    expect(m.getByText('Mehr DE')).toBeTruthy()
    expect(
      m.UNSAFE_getAllByType(MockView).find(v => v.props.collapsable === false),
    ).toBe(root)
    act(() => gapButton().onPress())
    expect(onFill).toHaveBeenCalledTimes(1)
    await act(async () => {
      pending.resolve(outcome)
      await pending.promise
    })
    const settled = snapshot(m)
    expect(settled.label).toBe(
      outcome === 'filled'
        ? 'Lädt DE'
        : outcome === 'failed'
          ? 'Fehler DE'
          : 'Mehr DE',
    )
    expect(settled.busy).toBe(outcome === 'filled')
    expect(settled.disabled).toBe(outcome === 'filled')
    expect(settled.loader).toBe(outcome === 'filled')
    if (outcome === 'filled') {
      act(() => gapButton().onPress())
      expect(onFill).toHaveBeenCalledTimes(1)
    } else {
      act(() => gapButton().onPress())
      expect(onFill).toHaveBeenCalledTimes(2)
      expect(snapshot(m).busy).toBe(true)
      await act(async () => {
        next.resolve('filled')
        await next.promise
      })
    }
    m.rerender(wrap(mockCreateElement(GapRow, {...props, isOpen: false})))
    expect(m.queryByTestId('followingGapBtn')).toBeNull()
    const after = m
      .UNSAFE_getAllByType(MockView)
      .find(v => v.props.collapsable === false)
    expect(after).toBe(root)
    m.unmount()
    expect(gapRowStatusAfterFill(outcome)).toBe(
      outcome === 'filled'
        ? 'filling'
        : outcome === 'failed'
          ? 'failed'
          : 'idle',
    )
  },
)
