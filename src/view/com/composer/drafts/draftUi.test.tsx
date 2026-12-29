import {createElement as mockCreateElement, type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {DraftItem} from './DraftItem'
import {DraftsButton} from './DraftsButton'
import {type DraftPostDisplay, type DraftSummary} from './state/schema'

let mockWeb = false
const mockEvents: string[] = []
const mockDialogOpen = jest.fn(() => {
  mockEvents.push('dialog')
})
const mockPromptOpen = jest.fn(() => {
  mockEvents.push('prompt')
})
const mockClose = jest.fn()
const mockDialog: DialogControlProps = {
  id: 'drafts',
  ref: {current: null},
  open: mockDialogOpen,
  close: mockClose,
}
const mockPrompt: DialogControlProps = {
  id: 'confirm',
  ref: {current: null},
  open: mockPromptOpen,
  close: mockClose,
}
const mockMetric = jest.fn((_name: string, _data: unknown) => {
  mockEvents.push('metric')
})
const mockSelect = jest.fn((_draft: DraftSummary) => {
  mockEvents.push('select')
})
const mockDelete = jest.fn((_draft: DraftSummary) => {
  mockEvents.push('delete')
})
const mockSave = jest.fn(() => Promise.resolve({success: true}))
const mockDiscard = jest.fn(() => {
  mockEvents.push('discard')
})
const mockStop = jest.fn(() => {
  mockEvents.push('stop')
})
const mockList = jest.fn(
  (_p: {
    control: DialogControlProps
    onSelectDraft: (d: DraftSummary) => void
  }) => {},
)
const mockPromptBasic = jest.fn(
  (_p: {
    onConfirm: () => void
    control: DialogControlProps
    title: string
    description: string
    confirmButtonCta: string
    confirmButtonColor: string
  }) => {},
)
const mockImage = jest.fn(
  (_p: {thumbnail: string; alt: string; maxWidth: number}) => {},
)
const mockGif = jest.fn((_p: {thumbnail: string; alt: string}) => {})
const mockVideo = jest.fn((_p: {thumbnail?: string; alt: string}) => {})
const mockLoad = jest.fn((path: string) => Promise.resolve('file://' + path))
const mockThumbnailValue = {
  uri: 'file://generated-thumb',
  width: 10,
  height: 20,
}
const mockThumbnail = jest.fn(
  (_url: string, _opts: {time: number; quality: number}) =>
    Promise.resolve(mockThumbnailValue),
)
const mockDebug = jest.fn((_text: string, _fields: unknown) => {})
const mockElapsed = jest.fn((_p: {timestamp: string}) => {})
const mockTheme = {
  name: 'light',
  atoms: {
    text_contrast_medium: {color: 'gray'},
    text_contrast_low: {color: 'silver'},
    bg: {backgroundColor: 'white'},
    bg_contrast_25: {backgroundColor: 'gray'},
    bg_contrast_50: {backgroundColor: 'lightgray'},
    bg_contrast_100: {backgroundColor: 'gray'},
    border_contrast_medium: {borderColor: 'gray'},
    border_contrast_low: {borderColor: 'silver'},
    shadow_sm: {shadowOpacity: 0.2},
  },
  palette: {yellow: 'gold'},
}
const mockInteraction = {pressed: false, hovered: false, focused: false}
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: {
    pt_md: {paddingTop: 12},
    pl_lg: {paddingLeft: 16},
    pr_md: {paddingRight: 12},
  },
  useTheme: () => mockTheme,
  select: (name: string, values: Record<string, unknown>) => values[name],
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (name: string, data: unknown) => mockMetric(name, data),
  }),
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockDialog}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockPrompt,
  Outer: ({children}: PropsWithChildren) => children,
  Content: ({children}: PropsWithChildren) => children,
  TitleText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
  DescriptionText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
  Actions: ({children}: PropsWithChildren) => children,
  Action: ({cta, onPress}: {cta: string; onPress: () => void}) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: cta, onPress},
      mockCreateElement(MockText, null, cta),
    ),
  Cancel: ({cta}: {cta: string}) => mockCreateElement(MockText, null, cta),
  Basic: (p: Parameters<typeof mockPromptBasic>[0]) => {
    mockPromptBasic(p)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
    disabled,
  }: {
    label: string
    onPress: (e: unknown) => void
    children?:
      React.ReactNode | ((i: typeof mockInteraction) => React.ReactNode)
    disabled?: boolean
  }) =>
    mockCreateElement(
      MockPressable,
      {accessibilityLabel: label, onPress, disabled},
      typeof children === 'function' ? children(mockInteraction) : children,
    ),
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Pressable', () => ({
  Pressable: ({
    children,
    accessibilityLabel,
    onPress,
  }: PropsWithChildren<{accessibilityLabel: string; onPress: () => void}>) =>
    mockCreateElement(MockPressable, {accessibilityLabel, onPress}, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/RichText', () => ({
  RichText: ({value}: {value: string}) =>
    mockCreateElement(MockText, null, value),
}))
jest.mock('#/components/MediaPreview', () => ({
  ImageItem: (p: Parameters<typeof mockImage>[0]) => {
    mockImage(p)
    return mockCreateElement(MockView, {testID: 'draftImage'})
  },
  GifItem: (p: Parameters<typeof mockGif>[0]) => {
    mockGif(p)
    return mockCreateElement(MockView, {testID: 'draftGif'})
  },
  VideoItem: (p: Parameters<typeof mockVideo>[0]) => {
    mockVideo(p)
    return mockCreateElement(MockView, {testID: 'draftVideo'})
  },
}))
jest.mock('#/view/com/util/TimeElapsed', () => {
  const component = (p: {
    timestamp: string
    children: (p: {timeElapsed: string}) => React.ReactNode
  }) => {
    mockElapsed(p)
    return p.children({timeElapsed: 'a minute ago'})
  }
  return {TimeElapsed: component, make: component}
})
jest.mock('#/lib/deviceName', () => ({
  FALLBACK_ANDROID: 'Android',
  FALLBACK_IOS: 'iOS',
  FALLBACK_WEB: 'Web',
}))
jest.mock('./state/DraftMediaStorage', () => ({
  loadMediaFromLocal: (p: string) => mockLoad(p),
}))
jest.mock('./state/DraftLogger', () => ({
  logger: {debug: (text: string, fields: unknown) => mockDebug(text, fields)},
}))
jest.mock('expo-video-thumbnails', () => ({
  getThumbnailAsync: (url: string, opts: Parameters<typeof mockThumbnail>[1]) =>
    mockThumbnail(url, opts),
}))
jest.mock('./DraftsListDialog', () => {
  const component = (p: Parameters<typeof mockList>[0]) => {
    mockList(p)
    return null
  }
  return {DraftsListDialog: component, make: component}
})
function wrap(children: React.ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const post: DraftPostDisplay = {id: 'post', text: 'hello'}
function summary(extra: Partial<DraftSummary> = {}): DraftSummary {
  return {
    id: 'draft',
    createdAt: '2026-12-01T10:00:00.000Z',
    updatedAt: '2026-12-01T10:00:00.000Z',
    draft: {posts: [{text: 'hello'}], deviceName: 'My Phone'},
    posts: [post],
    meta: {
      isOriginatingDevice: true,
      postCount: 1,
      replyCount: 0,
      hasMedia: false,
      mediaCount: 0,
      hasQuotes: false,
      quoteCount: 0,
    },
    ...extra,
  }
}
const root = summary()
function item(draft: DraftSummary) {
  return <DraftItem draft={draft} onSelect={mockSelect} onDelete={mockDelete} />
}
function button(
  extra: Partial<React.ComponentProps<typeof DraftsButton>> = {},
) {
  return (
    <DraftsButton
      onSelectDraft={mockSelect}
      onSaveDraft={mockSave}
      onDiscard={mockDiscard}
      isEmpty={false}
      isDirty
      isEditingDraft={false}
      isSaving={false}
      canSaveDraft
      hasPoll={false}
      textLength={42}
      {...extra}
    />
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = false
  mockEvents.length = 0
  mockLoad.mockReset()
  mockLoad.mockImplementation(path => Promise.resolve('file://' + path))
  mockThumbnail.mockReset()
  mockThumbnail.mockResolvedValue(mockThumbnailValue)
  mockSave.mockReset()
  mockSave.mockResolvedValue({success: true})
  i18n.load('en', en)
  i18n.load('de', de)
  i18n.activate('en')
})
afterEach(() => jest.restoreAllMocks())

it('keeps unsaved choice, draft save result gating, raw dialog callback and analytics/discard order', async () => {
  const r = await renderAsync(wrap(button({hasPoll: true})))
  expect(r.getByText('Save draft?')).toBeTruthy()
  expect(r.getByText(/Polls aren’t saved in drafts./)).toBeTruthy()
  expect(mockList.mock.lastCall?.[0]).toMatchObject({
    control: mockDialog,
    onSelectDraft: mockSelect,
  })
  fireEvent.press(r.getByLabelText('Drafts'))
  expect(mockEvents).toEqual(['prompt'])
  mockSave.mockResolvedValueOnce({success: false})
  await act(async () => {
    fireEvent.press(r.getByLabelText('Save draft'))
    await Promise.resolve()
  })
  expect(mockDialogOpen).not.toHaveBeenCalled()
  let finish: (v: {success: boolean}) => void = () => {}
  mockSave.mockReturnValueOnce(
    new Promise(resolve => {
      finish = resolve
    }),
  )
  fireEvent.press(r.getByLabelText('Save draft'))
  expect(mockDialogOpen).not.toHaveBeenCalled()
  await act(async () => {
    finish({success: true})
    await Promise.resolve()
  })
  expect(mockDialogOpen).toHaveBeenCalledTimes(1)
  fireEvent.press(r.getByLabelText('Discard'))
  expect(mockMetric).toHaveBeenLastCalledWith('draft:discard', {
    logContext: 'BeforeDraftsList',
    hadContent: true,
    textLength: 42,
  })
  expect(mockEvents.slice(-3)).toEqual(['metric', 'discard', 'dialog'])
  await r.rerenderAsync(wrap(button({isEmpty: true, isDirty: false})))
  fireEvent.press(r.getByLabelText('Drafts'))
  expect(mockEvents.at(-1)).toBe('dialog')
  await r.rerenderAsync(wrap(button({isSaving: true, canSaveDraft: false})))
  expect(
    r.getByLabelText('Saving draft…').props.accessibilityState,
  ).toMatchObject({disabled: true})
  expect(r.getByText('Discard draft?')).toBeTruthy()
  expect(r.queryByLabelText('Save draft')).toBeNull()
  await r.rerenderAsync(wrap(button({isEditingDraft: true})))
  expect(r.getByText('Save changes?')).toBeTruthy()
})

it('preserves metadata, original missing-only behavior, timestamp, raw select/delete and menu stop order', async () => {
  const external = summary({
    meta: {
      ...root.meta,
      isOriginatingDevice: false,
      hasMissingMedia: true,
      replyCount: 2,
      hasQuotes: true,
    },
    posts: [
      {
        ...post,
        images: [{localPath: 'external', altText: 'remote', exists: false}],
      },
    ],
  })
  const r = await renderAsync(wrap(item(external)))
  expect(r.getByText('Media stored on My Phone')).toBeTruthy()
  expect(r.getByText('Quote post')).toBeTruthy()
  expect(r.getByText('2 more posts')).toBeTruthy()
  expect(mockLoad).not.toHaveBeenCalled()
  expect(mockElapsed.mock.lastCall?.[0].timestamp).toBe(external.updatedAt)
  fireEvent.press(r.getByLabelText('Open draft'))
  expect(mockSelect.mock.lastCall?.[0]).toBe(external)
  fireEvent.press(r.getByLabelText('More options'), {stopPropagation: mockStop})
  expect(mockEvents.slice(-2)).toEqual(['stop', 'prompt'])
  const basic = mockPromptBasic.mock.lastCall?.[0]
  if (!basic) throw new Error('test prompt')
  expect(basic).toMatchObject({
    title: 'Discard draft?',
    description: 'This draft will be permanently deleted.',
    confirmButtonCta: 'Discard',
    confirmButtonColor: 'negative',
  })
  act(() => basic.onConfirm())
  expect(mockDelete.mock.lastCall?.[0]).toBe(external)
  await r.rerenderAsync(
    wrap(
      item({...external, draft: {...external.draft, deviceName: 'Android'}}),
    ),
  )
  expect(r.getByText('Media stored on another device')).toBeTruthy()
  const missingOnly = summary({meta: {...root.meta, hasMissingMedia: true}})
  await r.rerenderAsync(wrap(item(missingOnly)))
  expect(r.queryByText('Missing media')).toBeNull()
  await r.rerenderAsync(
    wrap(item({...missingOnly, meta: {...missingOnly.meta, hasQuotes: true}})),
  )
  expect(r.getByText('Missing media')).toBeTruthy()
})

it('loads native images sequentially, skips arbitrary media rejection, then generates and logs actual thumbnail payload', async () => {
  const media = summary({
    posts: [
      {
        ...post,
        images: [
          {localPath: 'one', altText: '', exists: true},
          {localPath: 'missing', altText: 'bad', exists: false},
          {localPath: 'two', altText: 'ok', exists: true},
        ],
        gif: {url: 'gif.url', alt: 'gif-alt', width: 10, height: 20},
        video: {localPath: 'video', altText: 'video-alt', exists: true},
      },
    ],
  })
  let finish: (v: string) => void = () => {}
  mockLoad
    .mockReturnValueOnce(
      new Promise(resolve => {
        finish = resolve
      }),
    )
    .mockRejectedValueOnce({failure: 'arbitrary raw'})
  const r = await renderAsync(wrap(item(media)))
  expect(mockLoad.mock.calls).toEqual([['one']])
  expect(r.queryByTestId('draftImage')).toBeNull()
  expect(r.getByTestId('draftGif')).toBeTruthy()
  await act(async () => {
    finish('file://one')
    await Promise.resolve()
  })
  expect(mockLoad.mock.calls).toEqual([
    ['one'],
    ['missing'],
    ['two'],
    ['video'],
  ])
  expect(r.getAllByTestId('draftImage')).toHaveLength(2)
  expect(mockImage.mock.calls[0][0]).toEqual({
    thumbnail: 'file://one',
    alt: '',
    maxWidth: 999,
  })
  expect(mockThumbnail).toHaveBeenLastCalledWith('file://video', {
    time: 0,
    quality: 0.2,
  })
  expect(mockDebug.mock.calls).toEqual([
    ['generating thumbnail of ', {url: 'file://video'}],
    ['thumbnail generated', {thumbnail: mockThumbnailValue}],
  ])
  expect(mockVideo.mock.lastCall?.[0]).toEqual({
    thumbnail: mockThumbnailValue.uri,
    alt: 'video-alt',
  })
})

it('uses web video sentinel without native thumbnail and retains existing no-image-reset behavior', async () => {
  mockWeb = true
  const media = summary({
    posts: [
      {
        ...post,
        images: [{localPath: 'one', altText: 'image', exists: true}],
        video: {localPath: 'video', altText: 'web-alt', exists: true},
      },
    ],
  })
  const r = await renderAsync(wrap(item(media)))
  expect(r.getByTestId('draftImage')).toBeTruthy()
  expect(r.getByTestId('draftVideo')).toBeTruthy()
  expect(mockVideo.mock.lastCall?.[0]).toEqual({
    thumbnail: undefined,
    alt: 'web-alt',
  })
  expect(mockThumbnail).not.toHaveBeenCalled()
  expect(mockDebug).not.toHaveBeenCalled()
  await r.rerenderAsync(wrap(item(summary())))
  expect(r.getByTestId('draftImage')).toBeTruthy()
  expect(r.queryByTestId('draftVideo')).toBeNull()
})

it('keeps actual German labels and same plural IDs', async () => {
  i18n.activate('de')
  const draft = summary({meta: {...root.meta, replyCount: 2}})
  const r = await renderAsync(wrap(item(draft)))
  const translated = i18n._.bind(i18n)
  const label = translated({id: 'E8hwNt', message: 'Open draft'})
  expect(r.getByLabelText(label)).toBeTruthy()
  expect(r.getByText('2 weitere Posts')).toBeTruthy()
})
