import {describe, expect, it} from '@jest/globals'

import {combinedDisplayName, sanitizeDisplayName} from '../displayNames'

describe('sanitizeDisplayName', () => {
  it('removes checkmarks, controls and repeated whitespace', () => {
    expect(sanitizeDisplayName(' ✅Alice\u202e  \u200bBob\u0000✓ ')).toBe(
      'Alice Bob',
    )
  })

  it('keeps ordinary Unicode names', () => {
    expect(sanitizeDisplayName('🦋 École עברית')).toBe('🦋 École עברית')
  })

  it('handles malformed runtime values and blurred profiles', () => {
    expect(Reflect.apply(sanitizeDisplayName, undefined, [null])).toBe('')
    expect(
      Reflect.apply(sanitizeDisplayName, undefined, ['Alice', {blur: true}]),
    ).toBe('')
    expect(Reflect.apply(sanitizeDisplayName, undefined, ['Alice', null])).toBe(
      'Alice',
    )
  })
})

describe('combinedDisplayName', () => {
  it('keeps handle and display-name defaults', () => {
    expect(combinedDisplayName({})).toBe('')
    expect(combinedDisplayName({displayName: 'Alice'})).toBe('')
    expect(combinedDisplayName({handle: 'alice.test'})).toBe('@alice.test')
    expect(
      combinedDisplayName({handle: 'alice.test', displayName: '✅Alice'}),
    ).toBe('Alice (@alice.test)')
    expect(combinedDisplayName({handle: 'alice.test', displayName: '✅'})).toBe(
      ' (@alice.test)',
    )
  })

  it('reads the handle and display name in the original order', () => {
    const reads: string[] = []
    expect(
      combinedDisplayName({
        get handle() {
          reads.push('handle')
          return 'alice.test'
        },
        get displayName() {
          reads.push('displayName')
          return 'Alice'
        },
      }),
    ).toBe('Alice (@alice.test)')
    expect(reads).toEqual(['handle', 'displayName'])
  })
})
