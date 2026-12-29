import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  useContext as mockUseContext,
  useState as mockUseState,
} from 'react'
import {
  Keyboard,
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {type SelfLabel} from '#/lib/moderation'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {createPostgateRecord} from '#/state/queries/postgate/PostgatePolicy'
import {type ThreadgateAllowUISetting} from '#/state/queries/threadgate/types'
import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import {LabelsBtn} from './labels/LabelsBtn'
import {ThreadgateBtn} from './threadgate/ThreadgateBtn'

let mockNative = false
let mockInitialNudged = false
const mockEvents: string[] = []
const mockLabelChange = jest.fn((_labels: string[]) => {})
const mockPostgateChange = jest.fn(
  (_postgate: app.bsky.feed.postgate.Main) => {},
)
const mockThreadgateChange = jest.fn(
  (_settings: ThreadgateAllowUISetting[]) => {},
)
const mockClose = jest.fn((_cb?: () => void) => {
  mockEvents.push('close')
})
const mockOpen = jest.fn(() => {
  mockEvents.push('open')
})
const mockControl: DialogControlProps = {
  id: 'settings',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
const mockGroup = jest.fn(
  (_props: {
    label: string
    values: string[]
    disabled: boolean
    onChange: (values: string[]) => void
  }) => {},
)
const mockToggleValues = createContext<string[]>([])
const mockPanel = jest.fn((_props: {active: boolean; adjacent?: string}) => {})
const mockTooltip = jest.fn(
  (_props: {
    visible: boolean
    onVisibleChange: (visible: boolean) => void
    modal: boolean
    position: string
  }) => {},
)
const mockNudged = jest.fn((_v: boolean) => {
  mockEvents.push('nudged')
})
const mockMetric = jest.fn((_key: string, _props: unknown) => {
  mockEvents.push('metric')
})
const mockLog = jest.fn(
  (_message: string, _details: {safeMessage: unknown}) => {},
)
const mockMutation = jest.fn(
  (_props: {onError: (err: unknown) => void; onSettled: () => void}) => {},
)
const mockPersist = jest.fn((_input: unknown) => {})
const mockPrefs = createContext<
  | {
      postInteractionSettings: {
        threadgateAllowRules?: unknown[]
        postgateEmbeddingRules?: unknown[]
      }
    }
  | undefined
>(undefined)
const mockPending = createContext(false)
const mockInteraction = jest.fn(
  (_props: {
    control: DialogControlProps
    onSave: () => void
    isSaving: boolean
    postgate: app.bsky.feed.postgate.Main
    onChangePostgate: (v: app.bsky.feed.postgate.Main) => void
    threadgateAllowUISettings: ThreadgateAllowUISetting[]
    onChangeThreadgateAllowUISettings: (v: ThreadgateAllowUISetting[]) => void
    hasPoll: boolean
    isDirty: boolean
    persist: boolean
    onChangePersist: (v: boolean) => void
  }) => {},
)
const mockTheme = {atoms: {text_contrast_medium: {color: 'gray'}}}
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: {},
  useTheme: () => mockTheme,
  web: (s: unknown) => (mockNative ? undefined : s),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  useDialogContext: () => mockControl,
  Outer: ({children}: PropsWithChildren) => children,
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    testID,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void; testID: string}>) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: label, testID, onPress},
      children,
    ),
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/forms/Toggle/Panel', () => {
  const toggle = jest.requireMock<typeof import('#/components/forms/Toggle')>(
    '#/components/forms/Toggle',
  )
  return {
    make: toggle.Panel,
    Group$make: toggle.PanelGroup,
    Text$make: toggle.PanelText,
    Icon$make: toggle.PanelIcon,
  }
})
jest.mock('#/components/forms/Toggle', () => ({
  Group: (props: PropsWithChildren<Parameters<typeof mockGroup>[0]>) => {
    mockGroup(props)
    return mockCreateElement(
      mockToggleValues.Provider,
      {value: props.values},
      mockCreateElement(
        MockView,
        {testID: 'labelGroup', accessibilityState: {disabled: props.disabled}},
        props.children,
      ),
    )
  },
  PanelGroup: ({children}: PropsWithChildren) => children,
  Item: ({
    name,
    children,
  }: {
    name: SelfLabel
    children: ({selected}: {selected: boolean}) => React.ReactNode
  }) => children({selected: mockUseContext(mockToggleValues).includes(name)}),
  Panel: (props: PropsWithChildren<Parameters<typeof mockPanel>[0]>) => {
    mockPanel(props)
    return props.children
  },
  Checkbox: () => null,
  PanelText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Tooltip', () => {
  const mock = {
    Outer: (props: PropsWithChildren<Parameters<typeof mockTooltip>[0]>) => {
      mockTooltip(props)
      return mockCreateElement(MockView, null, props.children)
    },
    Target: ({children}: PropsWithChildren) => children,
    BubbleText: ({children}: PropsWithChildren) =>
      mockCreateElement(MockText, null, children),
  }
  return {
    ...mock,
    OuterView$make: mock.Outer,
    TargetView$make: mock.Target,
    BubbleTextView$make: mock.BubbleText,
  }
})
jest.mock('#/storage/hooks/threadgateNudged', () => ({
  useThreadgateNudged: () => {
    const [nudged, set] = mockUseState(mockInitialNudged)
    return [
      nudged,
      (v: boolean) => {
        mockNudged(v)
        set(v)
      },
    ]
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (key: string, props: unknown) => mockMetric(key, props),
  }),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockUseContext(mockPrefs)}),
}))
jest.mock('#/state/queries/threadgate', () =>
  jest.requireActual('#/state/queries/threadgate/ThreadgatePolicy'),
)
jest.mock('#/state/queries/PostInteractionSettingsMutation', () => ({
  usePostInteractionSettingsMutation: (
    props: Parameters<typeof mockMutation>[0],
  ) => {
    mockMutation(props)
    return {
      mutate: (input: unknown) => mockPersist(input),
      isPending: mockUseContext(mockPending),
    }
  },
}))
jest.mock('#/components/dialogs/PostInteractionSettingsDialog', () => ({
  PostInteractionSettingsControlledDialog: (
    props: Parameters<typeof mockInteraction>[0],
  ) => {
    mockInteraction(props)
    return null
  },
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (message: string, details: {safeMessage: unknown}) =>
      mockLog(message, details),
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(
  children: React.ReactNode,
  prefs?: React.ContextType<typeof mockPrefs>,
  pending = false,
) {
  return (
    <I18nProvider i18n={i18n}>
      <mockPrefs.Provider value={prefs}>
        <mockPending.Provider value={pending}>{children}</mockPending.Provider>
      </mockPrefs.Provider>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockNative = false
  mockInitialNudged = false
  i18n.activate('en')
})
afterEach(() => {
  jest.restoreAllMocks()
  jest.useRealTimers()
})
function groups() {
  const [adult, other] = mockGroup.mock.calls.slice(-2).map(([v]) => v)
  if (!adult || !other) throw new Error('test groups')
  return {adult, other}
}
function interaction() {
  const v = mockInteraction.mock.lastCall?.[0]
  if (!v) throw new Error('test interaction')
  return v
}
function tooltip() {
  const v = mockTooltip.mock.lastCall?.[0]
  if (!v) throw new Error('test tooltip')
  return v
}

it('retains labels restored from future SDK label values when selecting a known warning', async () => {
  const labels = ['future-custom-label', 'sexual']
  await renderAsync(
    wrap(<LabelsBtn labels={labels} onChange={mockLabelChange} />),
  )
  const {adult} = groups()
  expect(adult.values).toBe(labels)
  act(() => adult.onChange(['nudity']))
  expect(mockLabelChange).toHaveBeenLastCalledWith([
    'future-custom-label',
    'nudity',
  ])
  act(() => adult.onChange([]))
  expect(mockLabelChange).toHaveBeenLastCalledWith(['future-custom-label'])
})

it('keeps content label replacement, last-choice/dedup order, descriptions, and original lock behavior', async () => {
  const dismiss = jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    mockEvents.push('dismiss')
  })
  const labels: SelfLabel[] = ['sexual', 'graphic-media', 'graphic-media']
  const r = await renderAsync(
    wrap(<LabelsBtn labels={labels} onChange={mockLabelChange} />),
  )
  expect(r.getByText('Labels added')).toBeTruthy()
  expect(r.getByText('Pictures meant for adults.')).toBeTruthy()
  expect(
    r.getByText(
      'Media that may be disturbing or inappropriate for some audiences.',
    ),
  ).toBeTruthy()
  fireEvent.press(r.getByTestId('labelsBtn'))
  expect(dismiss).toHaveBeenCalled()
  expect(mockEvents).toEqual(['dismiss', 'open'])
  const {adult, other} = groups()
  expect(adult.values).toBe(labels)
  expect(other.values).toBe(labels)
  expect(adult.disabled).toBe(false)
  expect(other.disabled).toBe(false)
  act(() => adult.onChange(['sexual', 'nudity']))
  expect(mockLabelChange).toHaveBeenLastCalledWith(['graphic-media', 'nudity'])
  act(() => adult.onChange([]))
  expect(mockLabelChange).toHaveBeenLastCalledWith(['graphic-media'])
  act(() => other.onChange(['graphic-media', 'sexual']))
  expect(mockLabelChange).toHaveBeenLastCalledWith(['sexual'])
  await r.rerenderAsync(
    wrap(
      <LabelsBtn
        labels={labels}
        lockedLabels={['sexual']}
        onChange={mockLabelChange}
      />,
    ),
  )
  expect(
    r
      .getAllByTestId('labelGroup')
      .map(
        x =>
          (x.props as {accessibilityState: {disabled: boolean}})
            .accessibilityState.disabled,
      ),
  ).toEqual([true, false])
  expect(
    r.getByText('Labels can be added when editing a post, but not removed.'),
  ).toBeTruthy()
  await r.rerenderAsync(
    wrap(
      <LabelsBtn
        labels={['porn', 'nudity']}
        lockedLabels={['graphic-media']}
        onChange={mockLabelChange}
      />,
    ),
  )
  expect(
    r
      .getAllByTestId('labelGroup')
      .map(
        x =>
          (x.props as {accessibilityState: {disabled: boolean}})
            .accessibilityState.disabled,
      ),
  ).toEqual([false, true])
  expect(r.getByText('Artistic or non-erotic nudity.')).toBeTruthy()
  expect(r.queryByText('Sexual activity or erotic nudity.')).toBeNull()
  fireEvent.press(r.getByTestId('confirmBtn'))
  expect(mockClose).toHaveBeenCalled()
})

const defaultPostgate = createPostgateRecord({post: ''})
const everybody: ThreadgateAllowUISetting[] = [{type: 'everybody'}]
const restricted: ThreadgateAllowUISetting[] = [
  {type: 'mention'},
  {type: 'list', list: 'at://did:plc:a/app.bsky.graph.list/list'},
]
const disabledPostgate = createPostgateRecord({
  post: '',
  embeddingRules: [{$type: 'app.bsky.feed.postgate#disableRule'}],
})
function button(
  postgate = defaultPostgate,
  settings = everybody,
  hasPoll = false,
) {
  return (
    <ThreadgateBtn
      postgate={postgate}
      onChangePostgate={mockPostgateChange}
      threadgateAllowUISettings={settings}
      onChangeThreadgateAllowUISettings={mockThreadgateChange}
      hasPoll={hasPoll}
    />
  )
}

it('preserves one-second tooltip lifecycle, native keyboard order, and original dirty/default interaction semantics', async () => {
  jest.useFakeTimers()
  mockNative = true
  jest.spyOn(Keyboard, 'isVisible').mockReturnValue(true)
  jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    mockEvents.push('dismiss')
  })
  const r = await renderAsync(wrap(button()))
  expect(tooltip()).toMatchObject({
    visible: false,
    modal: false,
    position: 'top',
  })
  expect(interaction()).toMatchObject({
    isDirty: false,
    persist: false,
    hasPoll: false,
  })
  expect(r.getByLabelText('Anyone can interact')).toBeTruthy()
  act(() => jest.advanceTimersByTime(999))
  expect(tooltip().visible).toBe(false)
  act(() => jest.advanceTimersByTime(1))
  expect(tooltip().visible).toBe(true)
  act(() => tooltip().onVisibleChange(true))
  expect(mockNudged).not.toHaveBeenCalled()
  fireEvent.press(r.getByTestId('openReplyGateButton'))
  expect(mockMetric).toHaveBeenLastCalledWith('composer:threadgate:open', {
    nudged: true,
  })
  expect(mockEvents).toEqual(['metric', 'dismiss', 'nudged', 'open'])
  expect(tooltip().visible).toBe(false)
  const noRules = {...defaultPostgate, embeddingRules: undefined}
  await r.rerenderAsync(wrap(button(noRules)))
  expect(r.getByLabelText('Anyone can interact')).toBeTruthy()
  expect(interaction().isDirty).toBe(true)
  await r.rerenderAsync(wrap(button(disabledPostgate, restricted, true)))
  expect(r.getByLabelText('Interaction limited')).toBeTruthy()
  expect(interaction()).toMatchObject({isDirty: true, hasPoll: true})
  const options = interaction()
  expect(options.postgate).toBe(disabledPostgate)
  expect(options.threadgateAllowUISettings).toBe(restricted)
  expect(options.onChangePostgate).toBe(mockPostgateChange)
  expect(options.onChangeThreadgateAllowUISettings).toBe(mockThreadgateChange)
})

it('preserves actual rule conversion, optional persistence, raw mutation errors and deferred reset', async () => {
  mockInitialNudged = true
  const rules = [
    {$type: 'app.bsky.feed.threadgate#mentionRule'},
    {
      $type: 'app.bsky.feed.threadgate#listRule',
      list: 'at://did:plc:a/app.bsky.graph.list/list',
    },
  ]
  const prefs = {
    postInteractionSettings: {
      threadgateAllowRules: rules,
      postgateEmbeddingRules: disabledPostgate.embeddingRules,
    },
  }
  const r = await renderAsync(
    wrap(button(disabledPostgate, restricted, true), prefs, true),
  )
  expect(interaction()).toMatchObject({
    isDirty: false,
    isSaving: true,
    persist: false,
    hasPoll: true,
  })
  act(() => interaction().onSave())
  expect(mockPersist).not.toHaveBeenCalled()
  expect(mockClose).toHaveBeenCalledTimes(1)
  act(() => interaction().onChangePersist(true))
  expect(interaction().persist).toBe(true)
  act(() => interaction().onSave())
  expect(mockPersist).toHaveBeenLastCalledWith({
    threadgateAllowRules: rules,
    postgateEmbeddingRules: disabledPostgate.embeddingRules,
  })
  const mutation = mockMutation.mock.lastCall?.[0]
  if (!mutation) throw new Error('test mutation')
  mutation.onError(new Error('Network request failed'))
  expect(mockLog).not.toHaveBeenCalled()
  const failure = new Error('permission denied')
  mutation.onError(failure)
  expect(mockLog).toHaveBeenLastCalledWith(
    'Failed to persist threadgate settings',
    {safeMessage: failure},
  )
  expect(mockLog.mock.lastCall?.[1].safeMessage).toBe(failure)
  mutation.onSettled()
  expect(interaction().persist).toBe(true)
  const afterClose = mockClose.mock.lastCall?.[0]
  if (!afterClose) throw new Error('test close callback')
  act(() => afterClose())
  expect(interaction().persist).toBe(false)
  await r.rerenderAsync(wrap(button(defaultPostgate, everybody), undefined))
  act(() => interaction().onChangePersist(true))
  act(() => interaction().onSave())
  expect(mockPersist).toHaveBeenLastCalledWith({
    threadgateAllowRules: undefined,
    postgateEmbeddingRules: [],
  })
})

it('cleans nudge timer on unmount and preserves German content warning labels', async () => {
  jest.useFakeTimers()
  const r = await renderAsync(wrap(button()))
  await r.unmountAsync()
  const calls = mockTooltip.mock.calls.length
  act(() => jest.advanceTimersByTime(1000))
  expect(mockTooltip).toHaveBeenCalledTimes(calls)
  jest.useRealTimers()
  act(() => i18n.activate('de'))
  const localized = await renderAsync(
    wrap(<LabelsBtn labels={[]} onChange={mockLabelChange} />),
  )
  expect(localized.getByLabelText('Inhaltswarnungen')).toBeTruthy()
})
