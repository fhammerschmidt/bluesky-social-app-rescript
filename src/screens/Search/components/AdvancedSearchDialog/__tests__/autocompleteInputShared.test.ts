import {
  appendSelection,
  lastTokenOf,
} from '../AutocompleteInput/autocompleteInputShared'

describe('advanced search autocomplete token helpers', () => {
  it('keeps completed tokens and follows JS Unicode whitespace', () => {
    expect(lastTokenOf('🐈  bsky')).toBe('bsky')
    expect(lastTokenOf('a\u00a0\ufeffb')).toBe('b')
    expect(lastTokenOf('a\u200bb')).toBe('a\u200bb')
    expect(lastTokenOf('first last ')).toBe('')
    expect(lastTokenOf('')).toBe('')
    expect(
      appendSelection('🐈  bsky', 'bsky', {
        key: 'profile',
        type: 'profile',
        value: 'bsky.app',
        profile: {did: 'did:plc:test', handle: 'bsky.app'},
      }),
    ).toBe('🐈  bsky.app ')
    expect(
      appendSelection('🐈  bsky', 'bsky', {
        key: 'tag',
        type: 'tag',
        value: 'tag',
        tag: 'tag',
      }),
    ).toBeNull()
  })
})
