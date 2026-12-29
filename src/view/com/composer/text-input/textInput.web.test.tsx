import {
  createRef,
  type ReactNode,
  useEffect as mockUseEffect,
  useMemo as mockUseMemo,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'
import {Editor as MockEditor, type EditorOptions} from '@tiptap/core'
import {JSDOM} from 'jsdom'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type TextInputProps, type TextInputRef} from './TextInput.types'
import {textInputWebEmitter} from './textInputWebEmitter'

const TextInput = jest.requireActual<typeof import('./TextInput')>(
  './TextInput.web.res.js',
).TextInput
const mockTheme = {
  atoms: {
    text: {color: 'black'},
    bg: {backgroundColor: 'white'},
    border_contrast_low: {borderColor: 'gray'},
    text_contrast_medium: {color: 'gray'},
    border_contrast_high: {borderColor: 'black'},
  },
}
const mockFonts = {scaleMultiplier: 1, family: 'system'}
const mockAutocomplete = jest.fn(() => Promise.resolve([]))
const mockOptions = jest.fn(
  (_options: Partial<EditorOptions>, _deps: unknown[]) => {},
)
const mockContent = jest.fn(
  (_props: {editor: MockEditor; style: Record<string, unknown>}) => {},
)
const mockNormalizedStyle = jest.fn(() => ({lineHeight: 23, fontSize: 17}))
// Keep the real TipTap editor, extensions and ProseMirror state. The React
// Native renderer cannot mount TipTap's DOM <div>, so expose the real editor
// instance through a host stand-in without emulating editor transactions.
jest.mock('@tiptap/react', () => ({
  useEditor: (options: Partial<EditorOptions>, deps: unknown[]) => {
    mockOptions(options, deps)
    const editor = mockUseMemo(
      () => new MockEditor({...options, injectCSS: false}),
      deps,
    )
    mockUseEffect(() => () => editor.destroy(), [editor])
    return editor
  },
  EditorContent: (props: {
    editor: MockEditor
    style: Record<string, unknown>
  }) => {
    mockContent(props)
    return <MockView testID="editor-content" />
  },
}))
jest.mock('#/alf', () => ({
  atoms: {text_lg: {}, leading_snug: {}, font_semi_bold: {}},
  useAlf: () => ({theme: mockTheme, fonts: mockFonts}),
}))
jest.mock('#/alf/typographyStyles', () => ({
  normalizeTextStyles: () => mockNormalizedStyle(),
}))
jest.mock('#/lib/hooks/useColorSchemeStyle', () => ({
  useColorSchemeStyle: (light: string) => light,
}))
jest.mock('#/state/queries/ActorAutocomplete', () => ({
  useActorAutocompleteFn: () => mockAutocomplete,
}))
jest.mock('./web/ComposerWebAutocomplete', () => ({
  createSuggestion: ({autocomplete}: {autocomplete: unknown}) => ({
    items: autocomplete,
  }),
}))
jest.mock('#/components/Portal', () => {
  const Component = (props: {children: ReactNode}) => props.children
  return {Portal: Component, make: Component}
})
jest.mock('#/components/Typography', () => ({
  Text: (props: {children: ReactNode}) => <MockText {...props} />,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: {children: ReactNode}) => (
      <MockView>{props.children}</MockView>
    ),
  },
  FadeIn: {duration: (n: number) => ({in: n})},
  FadeOut: {duration: (n: number) => ({out: n})},
}))

const dom = new JSDOM('<!doctype html><html><body></body></html>')
const domGlobals = {
  window: dom.window,
  document: dom.window.document,
  innerHeight: dom.window.innerHeight,
  getComputedStyle: dom.window.getComputedStyle.bind(dom.window),
  DOMParser: dom.window.DOMParser,
  Blob: dom.window.Blob,
  File: dom.window.File,
  requestAnimationFrame: (cb: FrameRequestCallback) =>
    setTimeout(() => cb(Date.now()), 0),
  cancelAnimationFrame: clearTimeout,
}
const originalGlobals = Object.keys(domGlobals).map(
  key => [key, Object.getOwnPropertyDescriptor(globalThis, key)] as const,
)
beforeAll(() => {
  for (const [key, value] of Object.entries(domGlobals))
    Object.defineProperty(globalThis, key, {value, configurable: true})
})
afterAll(() => {
  for (const [key, descriptor] of originalGlobals) {
    if (descriptor) Object.defineProperty(globalThis, key, descriptor)
    else Reflect.deleteProperty(globalThis, key)
  }
  dom.window.close()
})
beforeEach(() => {
  jest.clearAllMocks()
  textInputWebEmitter.removeAllListeners()
})

async function renderInput(overrides: Partial<TextInputProps> = {}) {
  const i18n = setupI18n({locale: 'de', messages: {en, de}})
  const ref = createRef<TextInputRef>()
  const props: TextInputProps = {
    ref,
    richtext: new RichText({text: 'first'}),
    webForceMinHeight: true,
    hasRightPadding: true,
    isActive: true,
    setRichText: jest.fn(),
    onPhotoPasted: jest.fn(),
    onPressPublish: jest.fn(),
    onNewLink: jest.fn(),
    onError: jest.fn(),
    onFocus: jest.fn(),
    ...overrides,
  }
  const render = (next: TextInputProps) => (
    <I18nProvider i18n={i18n}>
      <TextInput {...next} />
    </I18nProvider>
  )
  const r = await renderAsync(render(props))
  const options = () => mockOptions.mock.lastCall![0]
  const editor = () => mockContent.mock.lastCall![0].editor
  return {
    ...r,
    render,
    props,
    ref,
    editor,
    options,
    translated: i18n._.bind(i18n),
  }
}

test('constructs the real editor with identical extensions and live placeholder update', async () => {
  const r = await renderInput({placeholder: 'Compose', autoFocus: true})
  expect(r.options()).toMatchObject({
    autofocus: 'end',
    editable: true,
    injectCSS: true,
    shouldRerenderOnTransaction: false,
    coreExtensionOptions: {clipboardTextSerializer: {blockSeparator: '\n'}},
    editorProps: {attributes: {class: 'ProseMirror-light'}},
  })
  const editor = r.editor()
  expect(editor.getText()).toBe('first')
  expect(r.options().extensions?.map(extension => extension.name)).toEqual([
    'doc',
    'link-decorator',
    'tag-decorator',
    'mention',
    'paragraph',
    'placeholder',
    'text',
    'history',
    'hardBreak',
  ])
  expect(mockContent.mock.lastCall?.[0].style).toEqual({
    lineHeight: '23px',
    fontSize: 17,
    minHeight: 140,
  })
  const dispatch = jest.spyOn(editor.view, 'dispatch')
  await r.rerenderAsync(
    r.render({...r.props, placeholder: 'Changed', webForceMinHeight: false}),
  )
  expect(r.editor()).toBe(editor)
  expect(
    (
      editor.extensionManager.extensions.find(
        extension => extension.name === 'placeholder',
      )?.options as {placeholder?: string} | undefined
    )?.placeholder,
  ).toBe('Changed')
  expect(dispatch).toHaveBeenCalledWith(
    expect.objectContaining({
      meta: expect.objectContaining({addToHistory: false}),
    }),
  )
  expect(mockContent.mock.lastCall?.[0].style.minHeight).toBeUndefined()
})

test('preserves active event subscriptions, imperative callbacks and actual editor update', async () => {
  const r = await renderInput()
  const editor = r.editor()
  expect(textInputWebEmitter.listeners('publish')).toEqual([
    r.props.onPressPublish,
  ])
  expect(textInputWebEmitter.listeners('media-pasted')).toEqual([
    r.props.onPhotoPasted,
  ])
  expect(textInputWebEmitter.listenerCount('emoji-inserted')).toBe(1)
  await act(async () => {
    textInputWebEmitter.emit('publish')
    textInputWebEmitter.emit('media-pasted', 'data:uri')
    editor.commands.setContent('updated 🦋', true)
    await Promise.resolve()
  })
  expect(r.props.onPressPublish).toHaveBeenCalledWith()
  expect(r.props.onPhotoPasted).toHaveBeenCalledWith('data:uri')
  expect(r.props.setRichText).toHaveBeenLastCalledWith(
    expect.objectContaining({text: 'updated 🦋'}),
  )
  expect(r.ref.current?.maybeClosePopup()).toBe(false)
  const coords = {left: 1, right: 2, top: 3, bottom: 4, extra: true}
  jest.spyOn(editor.view, 'coordsAtPos').mockReturnValue(coords)
  expect(r.ref.current?.getCursorPosition()).toBe(coords)
  const commands = {focus: jest.fn(), deleteRange: jest.fn()}
  jest
    .spyOn(editor, 'commands', 'get')
    .mockReturnValue(commands as unknown as MockEditor['commands'])
  const chain = {blur: jest.fn()}
  jest
    .spyOn(editor, 'chain')
    .mockReturnValue(chain as unknown as ReturnType<MockEditor['chain']>)
  r.ref.current?.focus()
  r.ref.current?.blur()
  expect(commands.focus).toHaveBeenCalledTimes(1)
  expect(chain.blur).toHaveBeenCalledTimes(1)
  await r.rerenderAsync(r.render({...r.props, isActive: false}))
  expect(textInputWebEmitter.listenerCount('publish')).toBe(0)
  expect(textInputWebEmitter.listenerCount('media-pasted')).toBe(0)
  expect(textInputWebEmitter.listenerCount('emoji-inserted')).toBe(0)
})

test('clipboard parser actually creates ProseMirror paragraphs and plain-text paste suppresses rich paste', async () => {
  const r = await renderInput()
  const editor = r.editor()
  const context = editor.state.doc.resolve(1)
  const parser = r.options().editorProps!.clipboardTextParser!
  const slice = parser('a\r\n\rb\n', context, false, editor.view)
  expect(slice.content.toJSON()).toEqual([
    {type: 'paragraph', content: [{type: 'text', text: 'a'}]},
    {type: 'paragraph'},
    {type: 'paragraph', content: [{type: 'text', text: 'b'}]},
    {type: 'paragraph'},
  ])
  const pasteText = jest.spyOn(editor.view, 'pasteText').mockReturnValue(true)
  const event = {
    clipboardData: {
      types: ['text/html', 'text/plain'],
      getData: () => 'plain',
      items: [],
    },
  } as unknown as ClipboardEvent
  const paste = r.options().editorProps!.handlePaste!
  expect(paste(editor.view, event, slice)).toBe(true)
  expect(pasteText).toHaveBeenCalledWith('plain')
  expect(
    paste(editor.view, {clipboardData: null} as ClipboardEvent, slice),
  ).toBeUndefined()
  let reads = 0
  const absentEvent = {
    get clipboardData() {
      reads++
      return undefined
    },
  } as unknown as ClipboardEvent
  expect(paste(editor.view, absentEvent, slice)).toBeUndefined()
  expect(reads).toBe(1)
})

test('keyboard uses real grapheme splitting and handles only matching callbacks', async () => {
  const r = await renderInput({richtext: new RichText({text: 'x🦋'})})
  const editor = r.editor()
  const keyDown = r.options().editorProps!.handleKeyDown!
  const event = (code: string, ctrlKey = false) =>
    ({code, ctrlKey, metaKey: false, altKey: false}) as KeyboardEvent
  await act(async () => {
    editor.commands.setTextSelection(4)
    await Promise.resolve()
  })
  const deleteRange = jest.fn()
  jest
    .spyOn(editor, 'commands', 'get')
    .mockReturnValue({deleteRange} as unknown as MockEditor['commands'])
  expect(keyDown(editor.view, event('Backspace'))).toBe(true)
  expect(deleteRange).toHaveBeenCalledWith({from: 2, to: 4})
  expect(keyDown(editor.view, event('Backspace', true))).toBeUndefined()
  expect(keyDown(editor.view, event('Enter', true))).toBe(true)
  expect(r.props.onPressPublish).toHaveBeenCalledTimes(1)
})

test('actual document body drag listeners show overlay and clean up on inactive/unmount', async () => {
  const r = await renderInput()
  const drag = (type: string, types: string[]) =>
    Object.assign(new dom.window.Event(type, {cancelable: true}), {
      dataTransfer: {types, items: []},
    })
  await act(async () => {
    dom.window.document.body.dispatchEvent(drag('dragenter', ['text/plain']))
    await Promise.resolve()
  })
  expect(r.queryByText('Drop to add images')).toBeNull()
  const enter = drag('dragenter', ['Files'])
  await act(async () => {
    dom.window.document.body.dispatchEvent(enter)
    await Promise.resolve()
  })
  expect(enter.defaultPrevented).toBe(true)
  expect(r.queryByText(/Bilder/)).toBeTruthy()
  await act(async () => {
    dom.window.document.body.dispatchEvent(drag('drop', ['Files']))
    await Promise.resolve()
  })
  expect(r.queryByText(/Bilder/)).toBeNull()
  await r.rerenderAsync(r.render({...r.props, isActive: false}))
  const inactive = drag('dragenter', ['Files'])
  await act(async () => {
    dom.window.document.body.dispatchEvent(inactive)
    await Promise.resolve()
  })
  expect(inactive.defaultPrevented).toBe(false)
})
