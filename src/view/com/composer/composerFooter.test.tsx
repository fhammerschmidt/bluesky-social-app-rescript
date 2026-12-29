import {createElement as mockCreateElement, type PropsWithChildren} from 'react'
import {View as MockView} from 'react-native'
import {type ImagePickerAsset} from 'expo-image-picker'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync, renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ComposerImage} from '#/state/ComposerImageState'
import {ComposerFooter} from './ComposerFooter'
import {useAddImagesWithCap} from './ComposerMediaActions'
import {type SelectMediaButtonProps} from './SelectMediaButton'
import {type PostAction, type PostDraft} from './state/composer'
import {type VideoState} from './state/video'

type FooterProps = React.ComponentProps<typeof ComposerFooter>
let mockWeb = false
let mockPollsEnabled = true
let mockGtPhone = true
const mockToast = jest.fn((_text: string, _options: {type: string}) => {})
const mockError = jest.fn()
const mockCreateImage = jest.fn()
const mockMedia = jest.fn((_props: SelectMediaButtonProps) => {})
const mockCamera = jest.fn(
  (_props: {disabled: boolean; onAdd: (images: ComposerImage[]) => void}) => {},
)
const mockGif = jest.fn((_props: {disabled: boolean}) => {})
const mockPoll = jest.fn(
  (_props: {disabled: boolean; onPress: () => void}) => {},
)
const mockVideo = jest.fn((_props: {state: VideoState}) => {})
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockLanguage = jest.fn((_props: Record<string, unknown>) => {})
const mockProgress = jest.fn((_props: Record<string, unknown>) => {})
const mockEmojiRoot = jest.fn((_props: Record<string, unknown>) => {})
const mockTriggerProps = {
  accessibilityLabel: 'Emoji trigger',
  label: 'Overridden label',
  style: {color: 'red'},
  dataTag: 17,
}
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => ({
    atoms: {
      bg: {backgroundColor: '#222'},
      border_contrast_medium: {borderColor: '#333'},
    },
  }),
  useBreakpoints: () => ({gtPhone: mockGtPhone}),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    features: {PollsEnable: 'polls', enabled: () => mockPollsEnabled},
  }),
}))
jest.mock('#/components/Toast', () => ({
  show: (text: string, options: {type: string}) => mockToast(text, options),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockError(...args), warn: jest.fn()},
}))
jest.mock('#/state/queries/threadgate', () => ({
  createThreadgateRecord: jest.fn(),
}))
jest.mock('#/state/ComposerImageState', () => ({
  createComposerImage: (...args: unknown[]) => mockCreateImage(...args),
}))
jest.mock('react-native-reanimated', () => ({
  LayoutAnimationConfig: ({children}: PropsWithChildren) => children,
}))
jest.mock('./SelectMediaButton', () => {
  const component = (props: SelectMediaButtonProps) => {
    mockMedia(props)
    return null
  }
  return {SelectMediaButton: component, make: component}
})
jest.mock('./photos/OpenCameraBtn', () => {
  const component = (props: Parameters<typeof mockCamera>[0]) => {
    mockCamera(props)
    return null
  }
  return {OpenCameraBtn: component, make: component}
})
jest.mock('./photos/SelectGifBtn', () => ({
  SelectGifBtn: (props: Parameters<typeof mockGif>[0]) => {
    mockGif(props)
    return null
  },
}))
jest.mock('#/features/polls/PollButton', () => ({
  PollButton: (props: Parameters<typeof mockPoll>[0]) => {
    mockPoll(props)
    return null
  },
}))
jest.mock('./ComposerPresentation', () => ({
  ToolbarWrapper: ({children}: PropsWithChildren) => children,
  VideoUploadToolbar: (props: Parameters<typeof mockVideo>[0]) => {
    mockVideo(props)
    return null
  },
}))
jest.mock('./select-language/PostLanguageSelect', () => {
  const component = (props: Record<string, unknown>) => {
    mockLanguage(props)
    return null
  }
  return {PostLanguageSelect: component, make: component}
})
jest.mock('./char-progress/CharProgress', () => ({
  CharProgress: (props: Record<string, unknown>) => {
    mockProgress(props)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (props: Record<string, unknown>) => {
    mockButton(props)
    return mockCreateElement(MockView, null, props.children as React.ReactNode)
  },
}))
jest.mock('#/components/EmojiPicker/EmojiPicker', () => ({
  Root: (props: PropsWithChildren<Record<string, unknown>>) => {
    mockEmojiRoot(props)
    return props.children
  },
  Trigger: ({
    children,
  }: {
    children: (p: {props: Record<string, unknown>}) => React.ReactNode
  }) => children({props: mockTriggerProps}),
  Picker: () => null,
}))
jest.mock('#/components/icons/SvgIconEmoji', () => ({
  EmojiArc_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusLarge_Stroke2_Corner0_Rounded: () => null,
}))

const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const image = (id: string): ComposerImage => ({
  alt: '',
  source: {id, path: id, width: 10, height: 20, mime: 'image/png'},
})
const asset = (uri: string): ImagePickerAsset => ({
  uri,
  width: 10,
  height: 20,
  mimeType: 'image/png',
})
const post = (
  embed: Partial<PostDraft['embed']> = {},
  text = '',
): PostDraft => ({
  id: 'p',
  richtext: new RichText({text}),
  labels: [],
  shortenedGraphemeLength: 3,
  embed: {quote: undefined, media: undefined, link: undefined, ...embed},
})
const current = (): FooterProps => ({
  post: post(),
  dispatch: jest.fn(),
  canAddPoll: true,
  showAddButton: true,
  onError: jest.fn(),
  onSelectVideo: jest.fn(),
  onAddPost: jest.fn(),
  currentLanguages: ['en'],
  onSelectLanguage: jest.fn(),
  languageNudgeAt: 12,
  openGallery: true,
  textInputRef: {
    current: {
      focus: jest.fn(),
      blur: jest.fn(),
      getCursorPosition: jest.fn(),
      maybeClosePopup: jest.fn(),
    },
  },
})
const lastMedia = () => mockMedia.mock.calls.at(-1)![0]

beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = false
  mockPollsEnabled = true
  mockGtPhone = true
  i18n.activate('en')
})

test('gallery cap dispatches original whole-array identity below cap, slices partial input, warns without dispatch at cap', () => {
  const dispatch = jest.fn((_action: PostAction) => {})
  const next = [image('1'), image('2'), image('3')]
  const {result, rerender} = renderHook(
    ({count}: {count: number}) => useAddImagesWithCap(count, dispatch),
    {wrapper, initialProps: {count: 1}},
  )
  result.current(next)
  const firstAction = dispatch.mock.calls[0][0]
  expect(firstAction.type === 'embed_add_images' && firstAction.images).toBe(
    next,
  )
  rerender({count: 8})
  result.current(next)
  expect(dispatch.mock.calls[1][0]).toEqual({
    type: 'embed_add_images',
    images: next.slice(0, 2),
  })
  expect(mockToast).toHaveBeenLastCalledWith(
    'Only 2 of 3 images added; limit is 10',
    {type: 'warning'},
  )
  rerender({count: 10})
  result.current(next)
  expect(dispatch).toHaveBeenCalledTimes(2)
  expect(mockToast).toHaveBeenLastCalledWith(
    'You can only add up to 10 images per post',
    {type: 'warning'},
  )
  act(() => i18n.activate('de'))
  result.current(next)
  expect(mockToast.mock.calls.at(-1)![0]).not.toBe(
    'You can only add up to 10 images per post',
  )
})

test('selection completes images in resolution order, preserving raw metadata and warning order', async () => {
  const props = current()
  let resolveFirst!: (image: ComposerImage) => void
  let resolveSecond!: (image: ComposerImage) => void
  const first = image('1')
  const second = image('2')
  mockCreateImage
    .mockImplementationOnce(
      () =>
        new Promise(resolve => {
          resolveFirst = resolve
        }),
    )
    .mockImplementationOnce(
      () =>
        new Promise(resolve => {
          resolveSecond = resolve
        }),
    )
  await renderAsync(wrapper({children: <ComposerFooter {...props} />}))
  await act(async () => {
    const pending = lastMedia().onSelectAssets({
      type: 'image',
      assets: [asset('1'), asset('2')],
      errors: ['warning 1', 'warning 2'],
    })
    resolveSecond(second)
    await Promise.resolve()
    resolveFirst(first)
    await pending
  })
  expect(mockCreateImage.mock.calls).toEqual([
    [{path: '1', width: 10, height: 20, mime: 'image/png'}],
    [{path: '2', width: 10, height: 20, mime: 'image/png'}],
  ])
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'embed_add_images',
    images: [second, first],
  })
  expect(mockToast.mock.calls).toEqual([
    ['warning 1', {type: 'warning'}],
    ['warning 2', {type: 'warning'}],
  ])
})

test.each([
  new Error('broken'),
  'raw',
  12,
  false,
  1n,
  null,
  undefined,
  Symbol('raw'),
  {toString: () => 'object'},
  Object.assign(
    Object.setPrototypeOf(() => {}, Error.prototype),
    {message: 'callable error'},
  ),
])(
  'native rejection keeps partial images and formats the actual reason %#',
  async reason => {
    const props = current()
    const first = image('1')
    mockCreateImage.mockResolvedValueOnce(first).mockRejectedValueOnce(reason)
    await renderAsync(wrapper({children: <ComposerFooter {...props} />}))
    await act(async () => {
      await lastMedia().onSelectAssets({
        type: 'image',
        assets: [asset('1'), asset('2')],
        errors: ['later'],
      })
    })
    expect(mockError).toHaveBeenCalledWith('createComposerImage failed', {
      safeMessage: reason instanceof Error ? reason.message : String(reason),
    })
    expect(props.dispatch).toHaveBeenCalledWith({
      type: 'embed_add_images',
      images: [first],
    })
    expect(mockToast).toHaveBeenLastCalledWith('later', {type: 'warning'})
  },
)

test('video and GIF select first raw asset without awaiting the upload; poll focuses only empty visible text', async () => {
  const props = current()
  const video = asset('video')
  const onSelectVideo = jest.fn(
    (_postId: string, _asset: ImagePickerAsset) => new Promise<void>(() => {}),
  )
  const tree = await renderAsync(
    wrapper({
      children: <ComposerFooter {...props} onSelectVideo={onSelectVideo} />,
    }),
  )
  expect(lastMedia().autoOpen).toBe(true)
  for (const type of ['video', 'gif'] as const) {
    await act(async () => {
      await lastMedia().onSelectAssets({
        type,
        assets: [video, asset('other')],
        errors: ['warning'],
      })
    })
  }
  expect(onSelectVideo.mock.calls).toEqual([
    ['p', video],
    ['p', video],
  ])
  expect(onSelectVideo.mock.calls[0][1]).toBe(video)
  mockPoll.mock.calls.at(-1)![0].onPress()
  expect(props.dispatch).toHaveBeenLastCalledWith({type: 'poll_add'})
  expect(props.textInputRef.current?.focus).toHaveBeenCalledTimes(1)
  await tree.rerenderAsync(
    wrapper({
      children: (
        <ComposerFooter
          {...props}
          post={post({}, 'hello')}
          onSelectVideo={onSelectVideo}
        />
      ),
    }),
  )
  mockPoll.mock.calls.at(-1)![0].onPress()
  expect(props.textInputRef.current?.focus).toHaveBeenCalledTimes(1)
})

test('media cap, record policy and desktop emoji spread retain original child props', async () => {
  const props = current()
  mockWeb = true
  const gallery = Array.from({length: 10}, (_, i) => image(String(i)))
  const tree = await renderAsync(
    wrapper({
      children: (
        <ComposerFooter
          {...props}
          post={post({
            media: {type: 'gallery', images: gallery},
            quote: {type: 'link', uri: 'at://did:plc:a/app.bsky.feed.post/1'},
          })}
        />
      ),
    }),
  )
  expect(lastMedia()).toMatchObject({disabled: true, selectedAssetsCount: 10})
  expect(mockCamera.mock.calls.at(-1)![0].disabled).toBe(true)
  expect(mockGif.mock.calls.at(-1)![0].disabled).toBe(true)
  expect(mockPoll.mock.calls.at(-1)![0].disabled).toBe(true)
  expect(mockEmojiRoot.mock.calls.at(-1)![0].nextFocusRef).toBe(
    props.textInputRef,
  )
  expect(
    mockButton.mock.calls.find(([p]) => p.dataTag === 17)?.[0],
  ).toMatchObject({
    ...mockTriggerProps,
    variant: 'ghost',
    color: 'primary',
    shape: 'round',
  })
  expect(mockProgress.mock.calls.at(-1)![0]).toMatchObject({
    count: 3,
    style: {width: 65},
  })
  mockWeb = false
  const state = {status: 'error', video: null} as VideoState
  await tree.rerenderAsync(
    wrapper({
      children: (
        <ComposerFooter
          {...props}
          post={post({media: {type: 'video', video: state}})}
        />
      ),
    }),
  )
  expect(mockVideo.mock.calls.at(-1)![0].state).toBe(state)
})

test('memoized callbacks persist across equal dependencies and media selection resets after clearing', async () => {
  const props = current()
  const imagePost = post({media: {type: 'images', images: [image('1')]}})
  const tree = await renderAsync(
    wrapper({children: <ComposerFooter {...props} post={imagePost} />}),
  )
  const initialCallback = lastMedia().onSelectAssets
  await tree.rerenderAsync(
    wrapper({children: <ComposerFooter {...props} post={imagePost} />}),
  )
  expect(lastMedia().onSelectAssets).toBe(initialCallback)
  await act(async () => {
    await lastMedia().onSelectAssets({type: 'image', assets: [], errors: []})
  })
  expect(lastMedia().allowedAssetTypes).toBe('image')
  await tree.rerenderAsync(wrapper({children: <ComposerFooter {...props} />}))
  expect(lastMedia().allowedAssetTypes).toBeUndefined()
  // An unrecognized media discriminator follows the original disabled fallback.
  const unknownMedia = {type: 'unknown'} as unknown as NonNullable<
    PostDraft['embed']['media']
  >
  await tree.rerenderAsync(
    wrapper({
      children: (
        <ComposerFooter {...props} post={post({media: unknownMedia})} />
      ),
    }),
  )
  expect(lastMedia()).toMatchObject({disabled: true, selectedAssetsCount: 0})
})
