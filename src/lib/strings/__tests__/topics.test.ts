import {describe, expect, it} from '@jest/globals'

import {topicKey} from '../topics'

describe('topicKey', () => {
  it('normalizes canonically equivalent spellings', () => {
    expect(topicKey('E\u0301cole')).toBe('école')
    expect(topicKey('ÉCOLE')).toBe('école')
  })

  it('uses Unicode lowercasing and does not trim or compatibility-fold', () => {
    expect(topicKey(' İ ')).toBe(' i\u0307 ')
    expect(topicKey('Ａ')).toBe('ａ')
    expect(topicKey('ΟΣ')).toBe('ος')
  })
})
