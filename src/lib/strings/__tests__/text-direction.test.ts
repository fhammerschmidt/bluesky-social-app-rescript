import {describe, expect, it} from '@jest/globals'

import {isRTLText} from '../textDirection'

describe('isRTLText', () => {
  it('recognizes right-to-left text', () => {
    expect(isRTLText('עברית')).toBe(true)
    expect(isRTLText('العربية')).toBe(true)
  })

  it('recognizes left-to-right text', () => {
    expect(isRTLText('English')).toBe(false)
  })

  it('uses the first strong directional character', () => {
    expect(isRTLText('  123 🦋 עברית English')).toBe(true)
    expect(isRTLText('  123 🦋 English עברית')).toBe(false)
  })

  it('defaults to left-to-right when there are no strong characters', () => {
    expect(isRTLText('123 🦋 ...')).toBe(false)
    expect(isRTLText('')).toBe(false)
  })
})

describe('Unicode code points', () => {
  it('uses the first strong supplementary-plane character', () => {
    expect(isRTLText('  123 🦋 \u{1e900} English')).toBe(true)
    expect(isRTLText('  123 🦋 \u{10400} עברית')).toBe(false)
  })

  it('recognizes directional marks and isolated surrogates like for...of', () => {
    expect(isRTLText('\u200fEnglish')).toBe(true)
    expect(isRTLText('\u200eעברית')).toBe(false)
    expect(isRTLText('\ud800עברית')).toBe(false)
    expect(isRTLText('\udc00עברית')).toBe(false)
  })

  it('handles a long run of neutral characters', () => {
    expect(isRTLText(' '.repeat(50000) + 'עברית')).toBe(true)
    expect(isRTLText(' '.repeat(50000) + 'English')).toBe(false)
  })
})
