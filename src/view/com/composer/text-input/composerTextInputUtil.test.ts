import {type UriString} from '@atproto/lex'
import {RichText} from '@bsky/sdk/richtext'

import {type LinkFacetMatch, suggestLinkCardUri} from './composerTextInputUtil'

const one = 'https://example.com'
const two = 'https://example.org'
function match(uri: string, before: string, after: string): LinkFacetMatch {
  const encoder = new TextEncoder()
  return {
    rt: new RichText({text: before + uri + after}),
    facet: {
      index: {
        byteStart: encoder.encode(before).length,
        byteEnd: encoder.encode(before + uri).length,
      },
      features: [
        {$type: 'app.bsky.richtext.facet#link', uri: uri as UriString},
      ],
    },
  }
}

test('requires a stable link or explicit paste unless typing beyond punctuation', () => {
  const next = new Map([[one, match(one, '🙂', '')]])
  const past = new Set<string>()
  expect(suggestLinkCardUri(false, next, new Map(), past)).toBeUndefined()
  expect(suggestLinkCardUri(true, next, new Map(), past)).toBe(one)
  expect([...past]).toEqual([one])
  expect(suggestLinkCardUri(true, next, new Map(), past)).toBeUndefined()
  expect(suggestLinkCardUri(false, new Map(), next, past)).toBeUndefined()
  expect([...past]).toEqual([])
  const before = new Map([[one, match(one, '漢字 ', '.')]])
  const after = new Map([[one, match(one, '🐦 ', '. ')]])
  expect(suggestLinkCardUri(false, after, before, past)).toBe(one)
})

test('uses real UTF-8 byte offsets, including supplementary characters and combining marks', () => {
  const before = new Map([[one, match(one, '🦋 and a\u0301 ', '🫶')]])
  const after = new Map([[one, match(one, '🇦🇹 and a\u0301 ', '🫶')]])
  expect(suggestLinkCardUri(false, after, before, new Set())).toBe(one)
  const editing = new Map([[one, match(one, '🇦🇹 ', 'stilltyping')]])
  expect(suggestLinkCardUri(false, editing, before, new Set())).toBeUndefined()
})

test('preserves insertion order, removes stale suggestions and ignores malformed URLs', () => {
  const malformed = 'not-a-url'
  const next = new Map([
    [malformed, match(malformed, '', '')],
    [two, match(two, '', '')],
    [one, match(one, '', '')],
  ])
  const past = new Set(['https://stale.example'])
  expect(suggestLinkCardUri(true, next, new Map(), past)).toBe(two)
  expect([...past]).toEqual([two])
  expect(suggestLinkCardUri(true, next, new Map(), past)).toBe(one)
  expect([...past]).toEqual([two, one])
})
