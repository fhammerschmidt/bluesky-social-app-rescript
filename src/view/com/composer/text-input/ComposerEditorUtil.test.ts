import {type DidString} from '@atproto/lex'
import {RichText} from '@bsky/sdk/richtext'
import {Editor} from '@tiptap/core'
import {Document} from '@tiptap/extension-document'
import Hardbreak from '@tiptap/extension-hard-break'
import History from '@tiptap/extension-history'
import {Mention} from '@tiptap/extension-mention'
import {Paragraph} from '@tiptap/extension-paragraph'
import {Placeholder} from '@tiptap/extension-placeholder'
import {Text as TiptapText} from '@tiptap/extension-text'
import {JSDOM} from 'jsdom'

import {
  editorJsonToText,
  getImageOrVideoFromUri,
  richTextToEditorJson,
} from './ComposerEditorUtil'
import {LinkDecorator} from './web/LinkDecorator'
import {TagDecorator} from './web/TagDecorator'

const extensions = [
  Document,
  LinkDecorator,
  TagDecorator,
  Mention.configure({HTMLAttributes: {class: 'mention'}}),
  Paragraph,
  Placeholder.configure({placeholder: 'Compose'}),
  TiptapText,
  History,
  Hardbreak,
]
const mockBlobToDataUri = jest.fn((_blob: Blob) => Promise.resolve('data:mock'))
jest.mock('#/lib/media/mediaUtil', () => ({
  ...jest.requireActual('#/lib/media/mediaUtil'),
  blobToDataUri: (blob: Blob) => mockBlobToDataUri(blob),
}))

function itemList(...items: Partial<DataTransferItem>[]): DataTransferItemList {
  return items as unknown as DataTransferItemList
}
function mediaItem(file: File): Partial<DataTransferItem> {
  return {type: file.type, getAsFile: () => file}
}
function textItem() {
  let callback: ((value: string) => unknown) | undefined
  const item: Partial<DataTransferItem> = {
    type: 'text/plain',
    getAsString: value => {
      callback = value ?? undefined
    },
  }
  return {item, run: (value: string) => callback!(value)}
}
// Follow the existing app editor tests: install a separate DOM without asking
// Expo's native Jest preset to redefine JSDOM's protected window global.
const dom = new JSDOM('<!doctype html><html><body></body></html>')
const domGlobals = {
  window: dom.window,
  document: dom.window.document,
  innerHeight: dom.window.innerHeight,
  getComputedStyle: dom.window.getComputedStyle.bind(dom.window),
  DOMParser: dom.window.DOMParser,
  Blob: dom.window.Blob,
  File: dom.window.File,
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

let originalFetch: typeof globalThis.fetch
beforeEach(() => {
  jest.clearAllMocks()
  mockBlobToDataUri.mockResolvedValue('data:mock')
  originalFetch = globalThis.fetch
})
afterEach(() => {
  globalThis.fetch = originalFetch
  jest.restoreAllMocks()
})

test('real TipTap and ProseMirror DOM parser preserves whitespace, escapes HTML, and converts mentions', () => {
  const prefix = '  🦋 & <b>plain</b> "quoted" '
  const handle = '@alice.example'
  const suffix = ' tail\nnext'
  const encoder = new TextEncoder()
  const did = 'did:plc:abcdefghijklmnopqrstuvwx' as DidString
  const rt = new RichText({
    text: prefix + handle + suffix,
    facets: [
      {
        index: {
          byteStart: encoder.encode(prefix).length,
          byteEnd: encoder.encode(prefix + handle).length,
        },
        features: [{$type: 'app.bsky.richtext.facet#mention', did}],
      },
    ],
  })
  const json = richTextToEditorJson(rt, extensions)
  expect(json.type).toBe('doc')
  const text = editorJsonToText(json)
  expect(text).toContain('  🦋 & <b>plain</b> "quoted" ')
  expect(text).toContain('@' + did)
  expect(text).toContain(' tail')
  expect(text).not.toContain('@alice.example')
})

test('initializes the actual TipTap Editor with the converted document and reads edits back', () => {
  const initial = richTextToEditorJson(
    new RichText({text: '  plain & <text>'}),
    extensions,
  )
  const editor = new Editor({extensions, content: initial, injectCSS: false})
  try {
    expect(editorJsonToText(editor.getJSON())).toBe(editorJsonToText(initial))
    editor.commands.setContent({
      type: 'doc',
      content: [
        {type: 'paragraph', content: [{type: 'text', text: 'edited 🦋'}]},
      ],
    })
    expect(editorJsonToText(editor.getJSON())).toBe('edited 🦋')
  } finally {
    editor.destroy()
  }
})

test('walks paragraphs, hard breaks, mentions, empty and unknown nodes exactly', () => {
  expect(
    editorJsonToText({
      type: 'doc',
      content: [
        {
          type: 'paragraph',
          content: [
            {type: 'text', text: 'one'},
            {type: 'hardBreak'},
            {type: 'mention', attrs: {id: 'alice'}},
          ],
        },
        {type: 'paragraph'},
        {
          type: 'paragraph',
          content: [
            {type: 'mention'},
            {type: 'unknown', text: 'ignored'},
            {type: 'text', text: 'end'},
          ],
        },
      ],
    }),
  ).toBe('one\n@alice\n\n@end')
  expect(
    editorJsonToText({type: 'paragraph', content: [{type: 'text', text: 'x'}]}),
  ).toBe('x\n')
  expect(
    editorJsonToText(
      {type: 'paragraph', content: [{type: 'text', text: 'x'}]},
      true,
    ),
  ).toBe('x')
  expect(editorJsonToText({type: 'doc', content: []})).toBe('')
})

test('converts only supported file items and preserves independent Promise settlement order', async () => {
  const first = new File(['a'], 'first.png', {type: 'image/png'})
  const second = new File(['b'], 'second.mp4', {type: 'video/mp4'})
  const unsupported = new File(['c'], 'data.pdf', {type: 'application/pdf'})
  let finishFirst!: (uri: string) => void
  let finishSecond!: (uri: string) => void
  mockBlobToDataUri
    .mockImplementationOnce(
      () =>
        new Promise(resolve => {
          finishFirst = resolve
        }),
    )
    .mockImplementationOnce(
      () =>
        new Promise(resolve => {
          finishSecond = resolve
        }),
    )
  const callback = jest.fn()
  getImageOrVideoFromUri(
    itemList(mediaItem(first), mediaItem(unsupported), mediaItem(second)),
    callback,
  )
  expect(mockBlobToDataUri.mock.calls).toEqual([[first], [second]])
  expect(callback).not.toHaveBeenCalled()
  finishSecond('video')
  await Promise.resolve()
  expect(callback.mock.calls).toEqual([['video']])
  finishFirst('image')
  await Promise.resolve()
  expect(callback.mock.calls).toEqual([['video'], ['image']])
})

test('uses the actual image URL predicate and response Blob type, without awaiting conversion', async () => {
  const blob = new Blob(['image'], {type: 'image/png'})
  const fetchMock = jest.fn(() =>
    Promise.resolve({blob: () => Promise.resolve(blob)}),
  )
  globalThis.fetch = fetchMock as unknown as typeof fetch
  const text = textItem()
  const ignored = textItem()
  let finish!: (uri: string) => void
  mockBlobToDataUri.mockImplementationOnce(
    () =>
      new Promise(resolve => {
        finish = resolve
      }),
  )
  const callback = jest.fn()
  getImageOrVideoFromUri(itemList(text.item, ignored.item), callback)
  await ignored.run('https://example.test/not-an-image.txt')
  expect(fetchMock).not.toHaveBeenCalled()
  await text.run('https://example.test/picture.png')
  expect(fetchMock).toHaveBeenCalledWith('https://example.test/picture.png')
  expect(mockBlobToDataUri.mock.calls).toEqual([[blob]])
  expect(callback).not.toHaveBeenCalled()
  finish('converted')
  await Promise.resolve()
  expect(callback).toHaveBeenCalledWith('converted')
})

test('logs the raw conversion rejection and leaves the original raw fetch rejection to the async callback', async () => {
  const rawReason = {reason: 'conversion'}
  const log = jest.spyOn(console, 'error').mockImplementation(() => {})
  mockBlobToDataUri.mockRejectedValueOnce(rawReason)
  const callback = jest.fn()
  getImageOrVideoFromUri(
    itemList(mediaItem(new File(['x'], 'image.png', {type: 'image/png'}))),
    callback,
  )
  await Promise.resolve()
  expect(log.mock.lastCall?.[0]).toBe(rawReason)
  expect(callback).not.toHaveBeenCalled()
  const fetchReason = {reason: 'fetch'}
  globalThis.fetch = jest.fn().mockRejectedValue(fetchReason)
  const text = textItem()
  getImageOrVideoFromUri(itemList(text.item), callback)
  await expect(text.run('https://example.test/image.png')).rejects.toBe(
    fetchReason,
  )
  expect(callback).not.toHaveBeenCalled()
})

test('nullable file results are ignored with one actual getAsFile call per item', () => {
  const absentNull = jest.fn(() => null)
  const absentUndefined = jest.fn(() => undefined)
  const callback = jest.fn()
  getImageOrVideoFromUri(
    itemList(
      {type: 'image/png', getAsFile: absentNull},
      {
        type: 'video/mp4',
        getAsFile: absentUndefined as unknown as DataTransferItem['getAsFile'],
      },
    ),
    callback,
  )
  expect(absentNull).toHaveBeenCalledTimes(1)
  expect(absentUndefined).toHaveBeenCalledTimes(1)
  expect(callback).not.toHaveBeenCalled()
  expect(mockBlobToDataUri).not.toHaveBeenCalled()
})

test.each([undefined, null])(
  'JSON child and attribute getters treat %s as absent exactly once',
  absent => {
    const content = jest.fn(() => absent)
    const attrs = jest.fn(() => absent)
    const kind = jest.fn(() => absent)
    const doc = Object.defineProperty({type: 'doc'}, 'content', {get: content})
    const mention = Object.defineProperty({type: 'mention'}, 'attrs', {
      get: attrs,
    })
    const unknown = Object.defineProperty({}, 'type', {get: kind})
    expect(editorJsonToText(doc)).toBe('')
    expect(editorJsonToText(mention)).toBe('@')
    expect(editorJsonToText(unknown)).toBe('')
    expect(content).toHaveBeenCalledTimes(1)
    expect(attrs).toHaveBeenCalledTimes(1)
    expect(kind).toHaveBeenCalledTimes(1)
  },
)
