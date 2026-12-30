import {
  createElement as mockCreateElement,
  createRef,
  type PropsWithChildren,
  useEffect as mockUseEffect,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync, within} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {createPostgateRecord} from '#/state/queries/postgate/PostgatePolicy'
import {type ComposerOptsPostRef} from '#/state/shell/ShellComposerState'
import {type ComposerPills as PillsComponent} from './ComposerAttachments'
import {type ComposerFooter as FooterComponent} from './ComposerFooter'
import {ComposerFrame} from './ComposerFrame'
import {type ComposerPost as PostComponent} from './ComposerPost'
import {
  type ComposerTopBar as TopBarComponent,
  type ErrorBanner as ErrorComponent,
} from './ComposerPresentation'
import {type SuggestedLanguage as LanguageComponent} from './select-language/SuggestedLanguage'
import {type PostDraft} from './state/composer'
import {NO_VIDEO} from './state/ComposerVideoState'

type Props = React.ComponentProps<typeof ComposerFrame>
let mockNative = true
let mockIOS = true
let mockIPad = false
const mockKeyboard = jest.fn((_props: Record<string, unknown>) => {})
const mockScroll = jest.fn((_props: Record<string, unknown>) => {})
const mockTop = jest.fn(
  (_props: React.ComponentProps<typeof TopBarComponent>) => {},
)
const mockError = jest.fn(
  (_props: React.ComponentProps<typeof ErrorComponent>) => {},
)
const mockAlt = jest.fn((_props: {error: string}) => {})
const mockFooter = jest.fn(
  (_props: React.ComponentProps<typeof FooterComponent>) => {},
)
const mockPost = jest.fn(
  (_props: React.ComponentProps<typeof PostComponent>) => {},
)
const mockMount = jest.fn((_id: string) => {})
const mockPills = jest.fn(
  (_props: React.ComponentProps<typeof PillsComponent>) => {},
)
const mockLanguage = jest.fn(
  (_props: React.ComponentProps<typeof LanguageComponent>) => {},
)
const mockReply = jest.fn((_props: {replyTo: ComposerOptsPostRef}) => {})
const mockBasic = jest.fn(
  (_props: {
    title: string
    description: string
    confirmButtonCta: string
    onConfirm: () => void
  }) => {},
)
const mockAction = jest.fn(
  (_props: {cta: string; onPress: () => void; color: string}) => {},
)
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_IOS() {
    return mockIOS
  },
  get IS_IPAD() {
    return mockIPad
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  web: (style: unknown) => style,
  useTheme: () => ({palette: {contrast_200: '#aaa'}}),
}))
jest.mock('@bsky.app/bottom-sheet', () => ({
  BottomSheetPortalProvider: ({children}: PropsWithChildren) => children,
}))
jest.mock('react-native-keyboard-controller', () => ({
  KeyboardAvoidingView: (props: PropsWithChildren<Record<string, unknown>>) => {
    mockKeyboard(props)
    return mockCreateElement(MockView, {testID: 'keyboard'}, props.children)
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    ScrollView: (props: PropsWithChildren<Record<string, unknown>>) => {
      mockScroll(props)
      return mockCreateElement(MockView, {testID: 'scroll'}, props.children)
    },
  },
  scrollTo: jest.fn(),
}))
jest.mock('react-native-worklets', () => ({}))
jest.mock('#/lib/appState', () => ({useAppState: jest.fn()}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: jest.fn(),
}))
jest.mock('./ComposerPresentation', () => ({
  ComposerTopBar: (props: React.ComponentProps<typeof TopBarComponent>) => {
    mockTop(props)
    return props.children
  },
  ErrorBanner: (props: React.ComponentProps<typeof ErrorComponent>) => {
    mockError(props)
    return null
  },
  AltTextReminder: (props: {error: string}) => {
    mockAlt(props)
    return null
  },
}))
jest.mock('./ComposerFooter', () => ({
  ComposerFooter: (props: React.ComponentProps<typeof FooterComponent>) => {
    mockFooter(props)
    return mockCreateElement(MockView, {testID: 'footer'})
  },
}))
jest.mock('./ComposerPost', () => ({
  ComposerPost: (props: React.ComponentProps<typeof PostComponent>) => {
    mockPost(props)
    mockUseEffect(() => {
      mockMount(props.post.id)
    }, [])
    return mockCreateElement(MockView, {testID: 'post-' + props.post.id})
  },
}))
jest.mock('./ComposerAttachments', () => ({
  ComposerPills: (props: React.ComponentProps<typeof PillsComponent>) => {
    mockPills(props)
    return null
  },
}))
jest.mock('./select-language/SuggestedLanguage', () => {
  const Component = (props: React.ComponentProps<typeof LanguageComponent>) => {
    mockLanguage(props)
    return null
  }
  return {SuggestedLanguage: Component, make: Component}
})
jest.mock('./ComposerReplyTo', () => ({
  ComposerReplyTo: (props: {replyTo: ComposerOptsPostRef}) => {
    mockReply(props)
    return null
  },
}))
jest.mock('#/components/Prompt', () => ({
  Basic: (props: Parameters<typeof mockBasic>[0]) => {
    mockBasic(props)
    return mockCreateElement(MockText, null, props.title)
  },
  Outer: ({children}: PropsWithChildren) => children,
  Content: ({children}: PropsWithChildren) => children,
  TitleText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
  DescriptionText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
  Actions: ({children}: PropsWithChildren) => children,
  Action: (props: Parameters<typeof mockAction>[0]) => {
    mockAction(props)
    return mockCreateElement(MockText, null, props.cta)
  },
  Cancel: ({cta}: {cta: string}) => mockCreateElement(MockText, null, cta),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: React.ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const post = (id: string, text = ''): PostDraft => ({
  id,
  richtext: new RichText({text}),
  shortenedGraphemeLength: text.length,
  labels: [],
  embed: {quote: undefined, link: undefined, media: undefined},
})
function current(): Props {
  const posts = [post('a', 'first'), post('b', 'second')]
  return {
    composerState: {
      thread: {
        posts,
        postgate: createPostgateRecord({post: '', embeddingRules: []}),
        threadgate: [],
      },
      activePostIndex: 1,
      mutableNeedsFocusActive: false,
      isDirty: true,
    },
    activePost: posts[1],
    nextPost: undefined,
    replyTo: undefined,
    hasInitialQuote: true,
    topicsEnabled: true,
    textInputRef: createRef(),
    openGallery: true,
    replyToLanguages: ['de'],
    currentLanguages: ['en'],
    languageNudgeAt: 42,
    onAcceptSuggestedLanguage: jest.fn(),
    onLanguageNudge: jest.fn(),
    onSelectLanguage: jest.fn(),
    dispatch: jest.fn(),
    composerDispatch: jest.fn(),
    selectVideo: jest.fn(),
    clearVideo: jest.fn(),
    setError: jest.fn(),
    isPublishing: false,
    isSavingDraft: false,
    publishOnUpload: false,
    publishingStage: '',
    canPost: true,
    isComposerEmpty: false,
    allPostsWithinLimit: true,
    hasPoll: true,
    error: 'error',
    missingAltError: 'alt',
    erroredVideo: NO_VIDEO,
    erroredVideoPostId: 'b',
    viewStyles: {paddingBottom: 12},
    keyboardVerticalOffset: -12,
    scrollViewRef: {current: null} as unknown as Props['scrollViewRef'],
    scrollTracker: {
      scrollHandler: jest.fn(),
      onScrollViewLayout: jest.fn(),
      onScrollViewContentSizeChange: jest.fn(),
      topBarAnimatedStyle: {borderBottomWidth: 1, borderColor: 'red'},
      bottomBarAnimatedStyle: {borderTopWidth: 1, borderColor: 'red'},
    },
    onPressCancel: jest.fn(),
    onPressPublish: jest.fn(() => Promise.resolve()),
    handleSelectDraft: jest.fn(() => Promise.resolve()),
    saveCurrentDraft: jest.fn(() => Promise.resolve({success: true})),
    handleClearComposer: jest.fn(),
    onComposerPostPublish: jest.fn(),
    scrollIntoView: jest.fn(),
    pollQuestionErrorKey: 4,
    discardPromptControl: {} as Props['discardPromptControl'],
    emptyPostsPromptControl: {} as Props['emptyPostsPromptControl'],
    handleDiscard: jest.fn(),
    handleSaveDraft: jest.fn(() => Promise.resolve()),
    handleConfirmSkipEmpty: jest.fn(),
  }
}
beforeEach(() => {
  jest.clearAllMocks()
  mockNative = true
  mockIOS = true
  mockIPad = false
  i18n.activate('en')
})
test('native frame retains actual refs, child props and callback contracts', async () => {
  const props = current()
  const tree = await renderAsync(wrap(<ComposerFrame {...props} />))
  expect(mockKeyboard.mock.calls.at(-1)![0]).toMatchObject({
    testID: 'composePostView',
    behavior: 'padding',
    keyboardVerticalOffset: -12,
    automaticOffset: false,
  })
  expect(mockScroll.mock.calls.at(-1)![0]).toMatchObject({
    ref: props.scrollViewRef,
    onScroll: props.scrollTracker.scrollHandler,
    onLayout: props.scrollTracker.onScrollViewLayout,
    onContentSizeChange: props.scrollTracker.onScrollViewContentSizeChange,
    keyboardShouldPersistTaps: 'always',
  })
  expect(within(tree.getByTestId('scroll')).queryByTestId('footer')).toBeNull()
  expect(tree.getByTestId('footer')).toBeTruthy()
  const [first, second] = mockPost.mock.calls.map(([p]) => p)
  expect(first).toMatchObject({
    post: props.composerState.thread.posts[0],
    textInputRef: null,
    isFirstPost: true,
    isLastPost: false,
    isActive: false,
    isReply: false,
    isPartOfThread: true,
    canRemovePost: true,
    canRemoveQuote: false,
    pollQuestionErrorKey: 4,
  })
  expect(second).toMatchObject({
    post: props.activePost,
    textInputRef: props.textInputRef,
    isFirstPost: false,
    isLastPost: true,
    isActive: true,
    isReply: true,
    canRemoveQuote: true,
    pollQuestionErrorKey: 0,
  })
  expect(second.onSelectVideo).toBe(props.selectVideo)
  expect(second.onPollErrorShown).toBe(props.scrollIntoView)
  expect(second.onClearVideo).toBe(props.clearVideo)
  const footer = mockFooter.mock.calls.at(-1)![0]
  expect(footer).toMatchObject({
    post: props.activePost,
    textInputRef: props.textInputRef,
    canAddPoll: false,
    showAddButton: true,
    openGallery: true,
    languageNudgeAt: 42,
  })
  expect(footer.onSelectLanguage).toBe(props.onSelectLanguage)
  footer.onAddPost()
  expect(props.composerDispatch).toHaveBeenCalledWith({type: 'add_post'})
  const language = mockLanguage.mock.calls.at(-1)![0]
  expect(language.onAcceptSuggestedLanguage).toBe(
    props.onAcceptSuggestedLanguage,
  )
  expect(language.onNudge).toBe(props.onLanguageNudge)
  expect(mockPills.mock.calls.at(-1)![0].thread).toBe(
    props.composerState.thread,
  )
  const top = mockTop.mock.calls.at(-1)![0]
  expect(top).toMatchObject({
    isThread: true,
    isDirty: true,
    isEditingDraft: false,
    canPost: true,
    textLength: 5,
    hasPoll: true,
  })
  expect(top.onPublish()).toBeUndefined()
  expect(props.onPressPublish).toHaveBeenCalledTimes(1)
  expect(top.onCancel).toBe(props.onPressCancel)
  expect(top.onSaveDraft).toBe(props.saveCurrentDraft)
  expect(mockAlt.mock.calls.at(-1)![0].error).toBe('alt')
  const error = mockError.mock.calls.at(-1)![0]
  expect(error.videoState).toBe(NO_VIDEO)
  error.clearError()
  error.clearVideo()
  expect(props.setError).toHaveBeenCalledWith('')
  expect(props.clearVideo).toHaveBeenCalledWith('b')
})

test('web sticky footer appears once at active post and changing draft key remounts each post', async () => {
  mockNative = false
  mockIOS = false
  const props = current()
  const tree = await renderAsync(wrap(<ComposerFrame {...props} />))
  expect(mockKeyboard.mock.calls.at(-1)![0]).toMatchObject({behavior: 'height'})
  expect(within(tree.getByTestId('scroll')).getByTestId('footer')).toBeTruthy()
  expect(tree.getAllByTestId('footer')).toHaveLength(1)
  expect(mockMount.mock.calls).toEqual([['a'], ['b']])
  await tree.rerenderAsync(
    wrap(
      <ComposerFrame
        {...props}
        composerState={{...props.composerState, draftId: 'new-draft'}}
      />,
    ),
  )
  expect(mockMount.mock.calls).toEqual([['a'], ['b'], ['a'], ['b']])
  expect(tree.getAllByTestId('footer')).toHaveLength(1)
  expect(mockTop.mock.calls.at(-1)![0].isEditingDraft).toBe(true)
})

test('reply and first-post gating, skip prompt, and original draft save/discard options', async () => {
  const props = current()
  mockIPad = true
  const tree = await renderAsync(
    wrap(
      <ComposerFrame
        {...props}
        activePost={props.composerState.thread.posts[0]}
        nextPost={props.composerState.thread.posts[1]}
        composerState={{...props.composerState, activePostIndex: 0}}
      />,
    ),
  )
  expect(mockKeyboard.mock.calls.at(-1)![0].automaticOffset).toBe(true)
  expect(mockFooter.mock.calls.at(-1)![0]).toMatchObject({
    canAddPoll: true,
    showAddButton: true,
  })
  expect(
    tree.getByText('Save draft?', {includeHiddenElements: true}),
  ).toBeTruthy()
  await tree.rerenderAsync(
    wrap(<ComposerFrame {...props} nextPost={post('empty')} />),
  )
  expect(mockFooter.mock.calls.at(-1)![0].showAddButton).toBe(false)
  expect(
    tree.getByText('Polls aren’t saved in drafts.', {
      exact: false,
      includeHiddenElements: true,
    }),
  ).toBeTruthy()
  const save = mockAction.mock.calls.find(([p]) => p.cta === 'Save draft')![0]
  expect(save.onPress()).toBeUndefined()
  expect(props.handleSaveDraft).toHaveBeenCalledTimes(1)
  const skip = mockBasic.mock.calls.find(
    ([p]) => p.title === 'Skip empty posts?',
  )![0]
  expect(skip.onConfirm).toBe(props.handleConfirmSkipEmpty)
  await tree.rerenderAsync(
    wrap(<ComposerFrame {...props} allPostsWithinLimit={false} />),
  )
  expect(
    tree.getByText('Discard post?', {includeHiddenElements: true}),
  ).toBeTruthy()
  expect(
    tree.queryByText('Save draft', {includeHiddenElements: true}),
  ).toBeNull()
  const replyTo: ComposerOptsPostRef = {
    uri: 'at://did:plc:a/app.bsky.feed.post/1',
    cid: 'cid',
    text: 'reply',
    author: {did: 'did:plc:a', handle: 'a.test'},
  }
  await tree.rerenderAsync(
    wrap(<ComposerFrame {...props} replyTo={replyTo} publishOnUpload />),
  )
  expect(mockReply.mock.calls.at(-1)![0].replyTo).toBe(replyTo)
  expect(mockFooter.mock.calls.at(-1)![0].canAddPoll).toBe(false)
  expect(mockPost.mock.calls.at(-1)![0]).toMatchObject({
    isReply: true,
    topicDisabled: true,
  })
  expect(
    mockBasic.mock.calls.findLast(([p]) => p.title === 'Discard draft?')![0]
      .onConfirm,
  ).toBe(props.handleDiscard)
  act(() => i18n.activate('de'))
  expect(
    tree.getByText('Entwurf verwerfen?', {includeHiddenElements: true}),
  ).toBeTruthy()
})
