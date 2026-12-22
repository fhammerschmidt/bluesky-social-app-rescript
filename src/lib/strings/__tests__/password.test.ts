import {describe, expect, it} from '@jest/globals'

import {checkAndFormatResetCode} from '../password'

describe('checkAndFormatResetCode', () => {
  it.each<[string, string | false]>([
    [' abcdef1234 ', 'ABCDE-F1234'],
    ['abcde-f1234', 'ABCDE-F1234'],
    [' abc123 ', 'ABC123'],
    ['ß12345678', 'SS123-45678'],
    ['abcde-f123', false],
    ['abc de', false],
    ['---', false],
    ['', false],
    ['１２３４５', false],
  ])('formats %p as %p', (input, expected) => {
    expect(checkAndFormatResetCode(input)).toBe(expected)
  })
})
