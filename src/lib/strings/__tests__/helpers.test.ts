import {RichText} from '@bsky/sdk/richtext'

import {
  augmentSearchQuery,
  countLines,
  enforceLen,
  isOverMaxGraphemeCount,
} from '../helpers'

test('UTF-16 truncation, fractional and negative endpoints, and ellipse placement', () => {
  const text = 'a😀bc'
  expect(enforceLen(text, 3)).toBe('a😀')
  expect(enforceLen(text, 2)).toBe('a\ud83d')
  expect(enforceLen(text, 3.8, true, 'end')).toBe('a😀…')
  expect(enforceLen('abcdef', 3, true, 'middle')).toBe('a…f')
  expect(enforceLen('abcdef', 1, true, 'middle')).toBe('…abcdef')
  expect(enforceLen('abcdef', -1, true, 'middle')).toBe('abcde…bcdef')
  expect(enforceLen('abcdef', -1)).toBe('abcde')
  expect(enforceLen('', -1, true)).toBe('…')
  expect(enforceLen('abc', Number.NaN, true)).toBe('abc')
  expect(enforceLen('abc', Infinity, true)).toBe('abc')
})
test('grapheme count for raw and SDK-owned RichText, LF-only line count and exact quote normalization', () => {
  const text = '👨‍👩‍👧‍👦é'
  const rt = new RichText({text})
  expect(isOverMaxGraphemeCount({text, maxCount: 1})).toBe(true)
  expect(isOverMaxGraphemeCount({text: rt, maxCount: 1})).toBe(true)
  expect(isOverMaxGraphemeCount({text, maxCount: 2})).toBe(false)
  expect(isOverMaxGraphemeCount({text: rt, maxCount: 2})).toBe(false)
  expect(rt.text).toBe(text)
  expect(countLines(undefined)).toBe(0)
  expect(countLines('')).toBe(0)
  expect(countLines('a\r\nb\nc\rd')).toBe(2)
  expect(augmentSearchQuery('from:me “a”  ‘b’ “c”')).toBe(
    'from:me "a"  ‘b’ "c"',
  )
})
