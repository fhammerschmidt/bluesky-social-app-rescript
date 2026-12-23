import {CASHTAG_REGEX, TAG_REGEX, URL_REGEX} from '@bsky/sdk/richtext'
import {Editor, type Mark} from '@tiptap/core'
import {Document} from '@tiptap/extension-document'
import {Paragraph} from '@tiptap/extension-paragraph'
import {Text} from '@tiptap/extension-text'
import {type Plugin} from '@tiptap/pm/state'
import {type DecorationSet} from '@tiptap/pm/view'
import {JSDOM} from 'jsdom'

import {LinkDecorator} from './LinkDecorator'
import {TagDecorator} from './TagDecorator'

const dom = new JSDOM('<!doctype html><html><body></body></html>')
const domGlobals = {
  window: dom.window,
  document: dom.window.document,
  innerHeight: dom.window.innerHeight,
  getComputedStyle: dom.window.getComputedStyle.bind(dom.window),
  DOMParser: dom.window.DOMParser,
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

const editors: Editor[] = []
function editor(mark: Mark, paragraphs: string[]) {
  const instance = new Editor({
    extensions: [Document, Paragraph, Text, mark],
    injectCSS: false,
    content: {
      type: 'doc',
      content: paragraphs.map(text => ({
        type: 'paragraph',
        ...(text.length ? {content: [{type: 'text', text}]} : {}),
      })),
    },
  })
  editors.push(instance)
  return instance
}
function plugin(instance: Editor): Plugin {
  const match = instance.state.plugins.find(p => {
    const key = p.spec.key
    return (
      key !== undefined &&
      'key' in key &&
      typeof key.key === 'string' &&
      key.key.startsWith('link-decorator$')
    )
  })
  if (!match) throw new Error('Missing native decoration plugin')
  return match
}
function set(instance: Editor): DecorationSet {
  return plugin(instance).getState(instance.state) as DecorationSet
}
function decorations(instance: Editor) {
  return set(instance)
    .find()
    .map(({from, to}) => ({
      from,
      to,
      text: instance.state.doc.textBetween(from, to),
    }))
}
function expected(text: string, values: string[], offset = 1) {
  let index = 0
  return values.map(value => {
    const from = text.indexOf(value, index)
    if (from < 0) throw new Error('Expected substring not found')
    index = from + value.length
    return {from: offset + from, to: offset + index, text: value}
  })
}
afterEach(() => {
  for (const instance of editors.splice(0)) instance.destroy()
  URL_REGEX.lastIndex = 0
  TAG_REGEX.lastIndex = 0
  CASHTAG_REGEX.lastIndex = 0
  jest.restoreAllMocks()
})

test('actual link decorations retain original offsets and trailing punctuation rules', () => {
  const text =
    '🦋 https://example.com/a., and example.com/path) and (https://example.com/(keep))'
  const instance = editor(LinkDecorator, [text])
  expect(decorations(instance)).toEqual(
    expected(text, [
      'https://example.com/a.',
      'example.com/path',
      'https://example.com/(keep))',
    ]),
  )
  expect(
    Array.from(instance.view.dom.querySelectorAll('.autolink')).map(
      span => span.textContent,
    ),
  ).toEqual(decorations(instance).map(range => range.text))
  expect(instance.getJSON().content?.[0].content).toEqual([
    {type: 'text', text},
  ])
  expect(URL_REGEX.lastIndex).toBe(0)
})

test('actual hashtag/cashtag decorations include prefix, handle punctuation and reject invalid lengths', () => {
  const text =
    '🦋 #hello!! ＃world. #123 # $AAPL ($MSFT) $TOOLONG #' +
    'x'.repeat(65) +
    ' #' +
    'y'.repeat(64)
  const instance = editor(TagDecorator, [text])
  expect(decorations(instance)).toEqual(
    expected(text, [
      '#hello',
      '＃world',
      '$AAPL',
      '$MSFT',
      '#' + 'y'.repeat(64),
    ]),
  )
  expect(
    Array.from(instance.view.dom.querySelectorAll('.autolink')).map(
      span => span.textContent,
    ),
  ).toEqual(decorations(instance).map(range => range.text))
  expect(instance.getJSON().content?.[0].content).toEqual([
    {type: 'text', text},
  ])
  expect(TAG_REGEX.lastIndex).toBe(0)
  expect(CASHTAG_REGEX.lastIndex).toBe(0)
})

test('document changes recompute decorations, empty transactions map existing decorations', () => {
  const first = 'https://example.com/a #first'
  const second = '🦋 https://example.com/b #second'
  for (const mark of [LinkDecorator, TagDecorator]) {
    const instance = editor(mark, [first])
    const original = set(instance)
    const map = jest.spyOn(original, 'map')
    const transaction = instance.state.tr.setMeta('test', true)
    instance.view.dispatch(transaction)
    expect(map).toHaveBeenCalledWith(transaction.mapping, transaction.doc)
    expect(decorations(instance)).toEqual(
      expected(first, [
        mark.name === 'link-decorator' ? 'https://example.com/a' : '#first',
      ]),
    )
    instance.commands.setContent({
      type: 'doc',
      content: [{type: 'paragraph', content: [{type: 'text', text: second}]}],
    })
    expect(decorations(instance)).toEqual(
      expected(second, [
        mark.name === 'link-decorator' ? 'https://example.com/b' : '#second',
      ]),
    )
  }
})

test('multiple editors retain original link plugin instance lifetime and shared tag plugin', () => {
  const linkFirst = editor(LinkDecorator, ['https://example.com/a'])
  const linkSecond = editor(LinkDecorator, ['https://example.com/b'])
  expect(plugin(linkFirst)).not.toBe(plugin(linkSecond))
  const tagFirst = editor(TagDecorator, ['#first'])
  const tagSecond = editor(TagDecorator, ['#second'])
  expect(plugin(tagFirst)).toBe(plugin(tagSecond))
  expect(decorations(tagFirst)).toEqual([{from: 1, to: 7, text: '#first'}])
  expect(decorations(tagSecond)).toEqual([{from: 1, to: 8, text: '#second'}])
  expect(TagDecorator.name).toBe('tag-decorator')
  expect(LinkDecorator.name).toBe('link-decorator')
})

test('multi-paragraph UTF-16 offsets remain correct across empty nodes', () => {
  const first = '🦋 #first https://example.com/a'
  const second = '𐀀 #second https://example.com/b'
  for (const mark of [LinkDecorator, TagDecorator]) {
    const instance = editor(mark, [first, '', second])
    const a =
      mark.name === 'link-decorator' ? 'https://example.com/a' : '#first'
    const b =
      mark.name === 'link-decorator' ? 'https://example.com/b' : '#second'
    expect(decorations(instance)).toEqual([
      ...expected(first, [a]),
      ...expected(second, [b], first.length + 5),
    ])
  }
})
