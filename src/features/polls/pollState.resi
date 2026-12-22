type pollEnd = {duration?: float, endsAt?: string}
type pollOptionDraft = {id: string, text: string}
type pollDraft = {options: array<pollOptionDraft>, end: pollEnd, theme: PollThemes.theme}
let pollMinOptions: int
let pollMaxOptions: int
let pollOptionMaxGraphemes: int
let minute: float
let hour: float
let day: float
let pollDurations: array<float>
let pollDefaultDuration: float
let createPollDraft: unit => pollDraft
let addPollOption: pollDraft => pollDraft
let removePollOption: (pollDraft, string) => pollDraft
let updatePollOption: (pollDraft, string, string) => pollDraft
let reorderPollOptions: (pollDraft, array<string>) => pollDraft
let hasVisibleText: string => bool
let hasPollContent: pollDraft => bool
let isPollValid: pollDraft => bool
let hasPollEndPassed: (pollEnd, option<float>) => bool
