import {
  addPollOption,
  createPollDraft,
  day as DAY,
  hasPollEndPassed,
  isPollValid,
  pollDefaultDuration as POLL_DEFAULT_DURATION,
  type PollDraft,
  removePollOption,
  reorderPollOptions,
  updatePollOption,
} from '#/features/polls/pollState'

function poll(...texts: string[]): PollDraft {
  return {
    options: texts.map((text, i) => ({id: String(i), text})),
    end: {duration: POLL_DEFAULT_DURATION},
    theme: 'default',
  }
}

describe('isPollValid', () => {
  it('allows duplicate options', () => {
    expect(isPollValid(poll('Yes', 'Yes'))).toBe(true)
  })

  it.each([
    ['empty', ''],
    ['whitespace', '  \n'],
    ['zero-width space', '\u200B'],
    ['zero-width joiner and BOM', '\u200D\uFEFF'],
    ['Hangul filler', '\u3164'],
    ['word joiner and spaces', ' \u2060 '],
  ])('rejects an option that is only %s', (_, text) => {
    expect(isPollValid(poll('Yes', text))).toBe(false)
  })

  it('allows visible text around invisible characters', () => {
    expect(isPollValid(poll('Yes', '\u200BNo\u200B'))).toBe(true)
  })
})

describe('hasPollEndPassed', () => {
  const now = Date.parse('2026-12-15T12:00:00Z')

  it('never passes for a duration', () => {
    expect(hasPollEndPassed({duration: DAY}, now)).toBe(false)
  })

  it('passes at or after a custom end time', () => {
    expect(hasPollEndPassed({endsAt: '2026-12-15T11:59:00Z'}, now)).toBe(true)
    expect(hasPollEndPassed({endsAt: '2026-12-15T12:00:00Z'}, now)).toBe(true)
    expect(hasPollEndPassed({endsAt: '2026-12-15T12:01:00Z'}, now)).toBe(false)
  })
})

describe('poll draft changes', () => {
  it('creates independent default options and respects size limits', () => {
    const draft = createPollDraft()
    expect(draft.options).toHaveLength(2)
    expect(draft.options[0]).not.toBe(draft.options[1])
    expect(draft.end).toEqual({duration: POLL_DEFAULT_DURATION})
    expect(draft.theme).toBe('default')
    expect(removePollOption(draft, draft.options[0].id)).toBe(draft)
    const expanded = addPollOption(draft)
    expect(expanded.options).toHaveLength(3)
    expect(expanded.options[0]).toBe(draft.options[0])
    const max = poll('a', 'b', 'c', 'd', 'e', 'f')
    expect(addPollOption(max)).toBe(max)
  })

  it('keeps unlisted drag options at the end and preserves unaffected identities', () => {
    const draft = poll('A', 'B', 'C', 'D')
    const reordered = reorderPollOptions(draft, ['2', 'missing', '0'])
    expect(reordered.options.map(option => option.id)).toEqual([
      '2',
      '0',
      '1',
      '3',
    ])
    expect(reordered.options[0]).toBe(draft.options[2])
    const updated = updatePollOption(reordered, '0', 'new')
    expect(updated.options[1].text).toBe('new')
    expect(updated.options[0]).toBe(reordered.options[0])
    expect(draft.options[0].text).toBe('A')
    expect(updated.end).toBe(draft.end)
  })
})
