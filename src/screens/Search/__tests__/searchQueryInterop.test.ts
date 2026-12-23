import {
  buildSearchPostsV2Filters,
  extractSearchPostsParams,
  tokenizeQuery,
} from '#/state/queries/searchPostsParams'
import {
  definedFilterParams,
  filtersToApiParams,
  filtersToRouteParams,
  parseHistoryEntry,
  withoutFilterParams,
} from '#/screens/Search/searchParams'

test('route API retains omitted keys, route-clear undefined keys, and insertion order', () => {
  const api = filtersToApiParams({
    excludeTag: 'spam spam',
    author: 'alice bob',
    lang: 'en',
    replies: 'none',
  })
  expect(api).toStrictEqual({
    authors: ['alice', 'bob'],
    excludeHashtags: ['spam', 'spam'],
    language: 'en',
    excludeReplies: true,
  })
  expect(Object.keys(api)).toEqual([
    'authors',
    'excludeHashtags',
    'language',
    'excludeReplies',
  ])
  expect(filtersToApiParams({})).toStrictEqual({})
  expect(definedFilterParams({author: 'alice', tag: ''})).toStrictEqual({
    author: 'alice',
  })
  const clear = filtersToRouteParams({author: 'alice'})
  expect(Object.hasOwn(clear, 'tag')).toBe(true)
  expect(clear.tag).toBeUndefined()
  const symbol = Symbol('route')
  const input = {q: 'cats', author: 'alice', [symbol]: 42}
  const rest = withoutFilterParams(input)
  expect(rest).toStrictEqual({q: 'cats', [symbol]: 42})
  expect(input.author).toBe('alice')
})

test('tokenizer preserves UTF-16 and malformed groups, while embedded query keys appear in first-use order', () => {
  expect(
    tokenizeQuery('a\u00a0(😀 OR (b c)) "a\ud800 b" -\"unclosed phrase'),
  ).toEqual(['a', '(😀 OR (b c))', '"a\ud800 b"', '-"unclosed phrase'])
  const lifted = extractSearchPostsParams(
    'url:https://example.test/a:b from:@ from:later #tag from:me domain:example.test #tag',
  )
  expect(lifted).toStrictEqual({
    q: 'from:me',
    url: 'https://example.test/a:b',
    author: '',
    domain: 'example.test',
    tag: ['tag', 'tag'],
  })
  expect(Object.keys(lifted)).toEqual(['q', 'url', 'author', 'domain', 'tag'])
})

test('v2 filter merge preserves explicit scalar short-circuit, list union and malformed history fallbacks', () => {
  const embedded = {
    author: 'alice',
    tag: ['one', '', 'one'],
    get lang(): string {
      throw new Error('explicit language must short-circuit')
    },
  }
  expect(
    buildSearchPostsV2Filters(embedded, {
      author: 'alice bob',
      tag: 'two one',
      lang: 'en',
    }),
  ).toStrictEqual({
    authors: ['alice', 'bob'],
    hashtags: ['one', '', 'two'],
    languages: ['en'],
  })
  expect(buildSearchPostsV2Filters({})).toStrictEqual({})
  expect(
    parseHistoryEntry(
      '{"q":"cat","filters":{"author":"alice","tag":"undefined","media":truth}}',
    ),
  ).toStrictEqual({
    q: '{"q":"cat","filters":{"author":"alice","tag":"undefined","media":truth}}',
    filters: {},
  })
  expect(
    parseHistoryEntry(
      '{"q":"cat","filters":{"author":"alice","tag":"undefined","media":true}}',
    ),
  ).toStrictEqual({q: 'cat', filters: {author: 'alice'}})
})
