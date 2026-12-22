let pollMinOptions = 2
let pollMaxOptions = 6
let pollOptionMaxGraphemes = 25
let minute = 60.0 *. 1000.0
let hour = 60.0 *. minute
let day = 24.0 *. hour
// Poll lengths offered in the dialog in ms.
let pollDurations = [day]
let pollDefaultDuration = day

// PollEnd has two JS object shapes; optional fields preserve those shapes with no wrapper.
type pollEnd = {duration?: float, endsAt?: string}
type pollOptionDraft = {id: string, text: string}
type pollDraft = {options: array<pollOptionDraft>, end: pollEnd, theme: PollThemes.theme}
let createOption = (): pollOptionDraft => {id: Bindings.Nanoid.nonSecure(), text: ""}

let createPollDraft = (): pollDraft => {
  options: Array.fromInitializer(~length=pollMinOptions, _ => createOption()),
  end: {duration: pollDefaultDuration},
  theme: #default,
}

let addPollOption = poll =>
  if poll.options->Array.length >= pollMaxOptions {
    poll
  } else {
    {...poll, options: [...poll.options, createOption()]}
  }

let removePollOption = (poll, id) =>
  if poll.options->Array.length <= pollMinOptions {
    poll
  } else {
    {...poll, options: poll.options->Array.filter(o => o.id !== id)}
  }

let updatePollOption = (poll, id, text) => {
  ...poll,
  options: poll.options->Array.map(o => o.id === id ? {...o, text} : o),
}

// Missing ids keep their place at the end: a drag can commit after an edit.
let reorderPollOptions = (poll, ids) => {
  let byId = poll.options->Array.map(o => (o.id, o))->Map.fromArray
  let listed = Set.fromArray(ids)
  {
    ...poll,
    options: [
      ...ids->Array.flatMap(id =>
        switch byId->Map.get(id) {
        | Some(item) => [item]
        | None => []
        }
      ),
      ...poll.options->Array.filter(o => !(listed->Set.has(o.id))),
    ],
  }
}

// Whitespace and characters that render as nothing.
let invisible = /[\s\p{Default_Ignorable_Code_Point}]/gu
let hasVisibleText = text => text->String.replaceRegExp(invisible, "")->String.length > 0
let hasPollContent = poll => poll.options->Array.some(o => hasVisibleText(o.text))
// Every option needs visible text; duplicate options are allowed.
let isPollValid = poll => poll.options->Array.every(o => hasVisibleText(o.text))
@val @scope("Reflect") external hasField: (pollEnd, string) => bool = "has"
@get external readEnd: pollEnd => string = "endsAt"

// A relative duration starts when published; only exact end times pass.
let hasPollEndPassed = (end, now) => {
  let now = switch now {
  | Some(now) => now
  | None => Date.now()
  }
  hasField(end, "endsAt") && end->readEnd->Date.fromString->Date.getTime <= now
}
