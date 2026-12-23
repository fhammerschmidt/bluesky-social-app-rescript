import {
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactElement,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {parseCid} from '@atproto/lex'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {type VideoTelemetry} from '#/lib/media/video/videoTelemetry'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  AltTextReminder,
  ComposerTopBar,
  ErrorBanner,
  ToolbarWrapper,
  VideoUploadToolbar,
} from './ComposerPresentation'
import {
  createVideoState,
  NO_VIDEO,
  videoReducer,
} from './state/ComposerVideoState'
import {type VideoState} from './state/video'

jest.unmock('multiformats/cid')
let mockWeb = false
let mockGlass = false
const mockAnimations = jest.fn((_props: unknown) => {})
const mockDuration = jest.fn((ms: number) => ({duration: ms}))
const mockDrafts = jest.fn((_props: unknown) => {})
const mockProgress = jest.fn((_props: unknown) => {})
const mockAdmonition = jest.fn((_props: unknown) => {})
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: 'gray'},
    bg_contrast_25: {backgroundColor: '#222'},
    text_contrast_low: {color: 'darkgray'},
    border_contrast_low: {borderColor: '#ddd'},
  },
  palette: {primary_500: '#0af', negative_400: '#a00', negative_500: '#f00'},
}
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_LIQUID_GLASS() {
    return mockGlass
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => mockTheme,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: PropsWithChildren<{style?: unknown}>) => {
      mockAnimations(props)
      return mockCreateElement(MockView, null, props.children)
    },
  },
  FadeIn: {duration: (ms: number) => mockDuration(ms)},
  FadeOut: {duration: (ms: number) => mockDuration(ms)},
  ZoomIn: {duration: (ms: number) => mockDuration(ms)},
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    testID,
    disabled,
    children,
  }: PropsWithChildren<{
    label: string
    onPress: () => void
    testID?: string
    disabled?: boolean
  }>) =>
    mockCreateElement(
      MockPressable,
      {
        accessibilityLabel: label,
        accessibilityState: {disabled},
        onPress,
        testID,
        disabled,
      },
      children,
    ),
  ButtonText: MockText,
  ButtonIcon: () => null,
}))
jest.mock('#/view/com/composer/drafts/DraftsButton', () => ({
  DraftsButton: (props: unknown) => {
    mockDrafts(props)
    return mockCreateElement(MockText, {testID: 'drafts'}, 'Drafts')
  },
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: (props: PropsWithChildren<{type: string}>) => {
    mockAdmonition(props)
    return mockCreateElement(MockText, null, props.children)
  },
}))
jest.mock('react-native-progress', () => ({
  Circle: (props: unknown) => {
    mockProgress(props)
    return mockCreateElement(MockView, {testID: 'progress'})
  },
}))
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: () =>
    mockCreateElement(MockView, {testID: 'info'}),
}))
jest.mock('#/components/icons/SvgIconCircleCheck', () => ({
  CircleCheck_Stroke2_Corner0_Rounded: () =>
    mockCreateElement(MockView, {testID: 'done'}),
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))

async function render(element: ReactElement, locale: 'en' | 'de' = 'en') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return renderAsync(<I18nProvider i18n={i18n}>{element}</I18nProvider>)
}

const props = (): Parameters<typeof ComposerTopBar>[0] => ({
  isPublishing: false,
  isSavingDraft: false,
  publishingStage: 'Publishing…',
  canPost: true,
  isReply: false,
  isPublishQueued: false,
  isThread: false,
  onCancel: jest.fn(),
  onPublish: jest.fn(),
  onSelectDraft: jest.fn(),
  onSaveDraft: jest.fn(() => Promise.resolve({success: true})),
  onDiscard: jest.fn(),
  isEmpty: false,
  isDirty: true,
  isEditingDraft: false,
  canSaveDraft: true,
  hasPoll: false,
  textLength: 20,
  topBarAnimatedStyle: {opacity: 1},
  children: <MockText>Bar child</MockText>,
})
const telemetry: VideoTelemetry = {
  uploadId: 'video-test',
  engine: 'test',
  picked: jest.fn(),
  compressStarted: jest.fn(),
  probed: jest.fn(),
  compressSkipped: jest.fn(),
  compressCompleted: jest.fn(),
  compressFailed: jest.fn(),
  uploadStarted: jest.fn(),
  uploadCompleted: jest.fn(),
  uploadFailed: jest.fn(),
  processingStarted: jest.fn(),
  processingCompleted: jest.fn(),
  processingFailed: jest.fn(),
  published: jest.fn(),
}
const makeState = () => {
  const controller = new AbortController()
  const base = createVideoState(
    {uri: 'file://video.mp4', width: 10, height: 20, type: 'video'},
    controller,
    telemetry,
  )
  const signal = controller.signal
  const uploading = videoReducer(base, {
    type: 'compressing_to_uploading',
    video: {uri: 'file://out.gif', mimeType: 'image/gif', size: 5},
    compressionSkipped: false,
    signal,
  })
  const processing = videoReducer(uploading, {
    type: 'uploading_to_processing',
    jobId: 'job123',
    signal,
  })
  const error = videoReducer(processing, {
    type: 'to_error',
    error: 'video failed',
    signal,
  })
  const done = videoReducer(processing, {
    type: 'to_done',
    blobRef: {
      $type: 'blob',
      ref: parseCid(
        'bafkreibq3lmclwphfiidatqr3jkvwrrxpcj3k27kb2zyx4gd4wngevqmta',
      ),
      mimeType: 'image/gif',
      size: 5,
    },
    signal,
  })
  return {base, uploading, processing, error, done}
}
beforeEach(() => {
  mockWeb = false
  mockGlass = false
  jest.clearAllMocks()
})

test.each([
  [false, false, 'Publish post', 'Post'],
  [false, true, 'Publish posts', 'Post All'],
  [true, false, 'Publish reply', 'Reply'],
  [true, true, 'Publish replies', 'Reply'],
] as const)(
  'top bar reply=%s thread=%s preserves labels and callback identities',
  async (isReply, isThread, label, text) => {
    const p = {...props(), isReply, isThread}
    const tree = await render(<ComposerTopBar {...p} />)
    expect(tree.getByText('Bar child')).toBeTruthy()
    expect(tree.getByText(text)).toBeTruthy()
    const publish = tree.getByLabelText(label)
    fireEvent.press(publish)
    expect(p.onPublish).toHaveBeenCalledTimes(1)
    fireEvent.press(tree.getByLabelText('Cancel'))
    expect(p.onCancel).toHaveBeenCalledTimes(1)
    expect(Boolean(tree.queryByTestId('drafts'))).toBe(!isReply)
    if (!isReply)
      expect(mockDrafts).toHaveBeenCalledWith(
        expect.objectContaining({
          onSaveDraft: p.onSaveDraft,
          onSelectDraft: p.onSelectDraft,
          onDiscard: p.onDiscard,
          textLength: p.textLength,
        }),
      )
  },
)
test('top bar saving/publishing gates and liquid glass style branch', async () => {
  mockGlass = true
  const p = {
    ...props(),
    isSavingDraft: true,
    isPublishQueued: true,
    canPost: false,
  }
  const tree = await render(<ComposerTopBar {...p} />)
  fireEvent.press(tree.getByTestId('composerPublishBtn'))
  fireEvent.press(tree.getByLabelText('Cancel'))
  expect(p.onPublish).not.toHaveBeenCalled()
  expect(p.onCancel).not.toHaveBeenCalled()
  expect(tree.getByTestId('drafts')).toBeTruthy()
  const other = await render(<ComposerTopBar {...p} isPublishing />)
  expect(other.getByText(p.publishingStage)).toBeTruthy()
  expect(other.queryByTestId('composerPublishBtn')).toBeNull()
  expect(other.queryByTestId('drafts')).toBeNull()
})

test('standard error wins, video job ID stays visible, dismiss chooses original callback', async () => {
  const {error} = makeState()
  const clearError = jest.fn(),
    clearVideo = jest.fn()
  const tree = await render(
    <ErrorBanner
      error="standard failed"
      videoState={error}
      clearError={clearError}
      clearVideo={clearVideo}
    />,
  )
  expect(tree.getByText('standard failed')).toBeTruthy()
  expect(tree.queryByText('video failed')).toBeNull()
  expect(tree.getByText('Job ID: job123')).toBeTruthy()
  fireEvent.press(tree.getByLabelText('Dismiss error'))
  expect(clearError).toHaveBeenCalledTimes(1)
  expect(clearVideo).not.toHaveBeenCalled()
  const second = await render(
    <ErrorBanner
      error=""
      videoState={error}
      clearError={clearError}
      clearVideo={clearVideo}
    />,
  )
  expect(second.getByText('video failed')).toBeTruthy()
  fireEvent.press(second.getByLabelText('Dismiss error'))
  expect(clearVideo).toHaveBeenCalledTimes(1)
  const empty = await render(
    <ErrorBanner
      error=""
      videoState={NO_VIDEO}
      clearError={clearError}
      clearVideo={clearVideo}
    />,
  )
  expect(empty.toJSON()).toBeNull()
})
test('alt text reminder retains error styling and children', async () => {
  const tree = await render(<AltTextReminder error="Missing alt text" />)
  expect(tree.getByText('Missing alt text')).toBeTruthy()
  expect(mockAdmonition).toHaveBeenCalledWith(
    expect.objectContaining({type: 'error'}),
  )
})
test('toolbar is direct children on web and animated on native', async () => {
  mockWeb = true
  const element = <MockText>Toolbar child</MockText>
  const web = await render(
    <ToolbarWrapper style={{opacity: 0.5}}>{element}</ToolbarWrapper>,
  )
  expect(web.getByText('Toolbar child')).toBeTruthy()
  expect(mockAnimations).not.toHaveBeenCalled()
  mockWeb = false
  const style = {opacity: 0.5}
  const native = await render(
    <ToolbarWrapper style={style}>{element}</ToolbarWrapper>,
  )
  expect(native.getByText('Toolbar child')).toBeTruthy()
  expect(mockAnimations).toHaveBeenCalledWith(expect.objectContaining({style}))
  expect(mockDuration).toHaveBeenCalledWith(400)
})
test('video progress stages, GIF labels and error/done visuals', async () => {
  mockWeb = true
  const states = makeState()
  const cases: [VideoState, string][] = [
    [states.base, 'Compressing video...'],
    [states.uploading, 'Uploading GIF...'],
    [states.processing, 'Processing GIF...'],
    [states.error, 'Error'],
    [states.done, 'GIF uploaded'],
  ]
  for (const [state, text] of cases) {
    mockProgress.mockClear()
    const tree = await render(<VideoUploadToolbar state={state} />)
    expect(tree.getByText(text)).toBeTruthy()
    if (state.status === 'done') {
      expect(tree.getByTestId('done')).toBeTruthy()
      expect(mockProgress).not.toHaveBeenCalled()
    } else {
      expect(mockProgress).toHaveBeenCalledWith(
        expect.objectContaining({
          progress: state.status === 'error' ? 1 : state.progress,
          color: state.status === 'error' ? '#f00' : '#0af',
          borderColor: '#ddd',
        }),
      )
    }
  }
})
test('same message IDs also render translated German labels', async () => {
  const tree = await render(<ComposerTopBar {...props()} />, 'de')
  expect(tree.queryByLabelText('Cancel')).toBeNull()
  expect(tree.getByTestId('composerPublishBtn')).toBeTruthy()
  const {error} = makeState()
  const banner = await render(
    <ErrorBanner
      error=""
      videoState={error}
      clearError={() => {}}
      clearVideo={() => {}}
    />,
    'de',
  )
  expect(banner.getByText('video failed')).toBeTruthy()
  expect(banner.queryByLabelText('Dismiss error')).toBeNull()
})

test('upload toolbar renders errors before there is any compressed video', async () => {
  mockWeb = true
  const {base} = makeState()
  const earlyError = videoReducer(base, {
    type: 'to_error',
    error: 'Compression failed',
    signal: base.abortController.signal,
  })
  expect(earlyError.status).toBe('error')
  expect(earlyError.video).toBeNull()
  const tree = await render(<VideoUploadToolbar state={earlyError} />)
  expect(tree.getByText('Error')).toBeTruthy()
  expect(mockProgress).toHaveBeenCalledWith(
    expect.objectContaining({progress: 1, color: '#f00'}),
  )
})
