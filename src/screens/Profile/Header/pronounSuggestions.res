/*
 * Quick picks use full subject/object forms; combined picks retain the
 * subject forms in the order they were selected.
 */
let subjectOf = suggestion => suggestion->String.split("/")->Array.getUnsafe(0)->String.trim
let normalize = text => text->String.trim->String.toLocaleLowerCase

let parsePronouns = (value, suggestions) => {
  let text = normalize(value)
  if text == "" {
    Null.Value([])
  } else {
    let full = suggestions->Array.findIndex(s => normalize(s) == text)
    if full != -1 {
      Null.Value([full])
    } else {
      let subjects = suggestions->Array.map(s => normalize(subjectOf(s)))
      let parts = text->String.split("/")
      let indexes = []
      let rec collect = i =>
        if i >= parts->Array.length {
          indexes->Array.length > 1 ? Null.Value(indexes) : Null.null
        } else {
          let index = subjects->Array.indexOf(parts->Array.getUnsafe(i)->String.trim)
          if index == -1 || indexes->Array.includes(index) {
            Null.null
          } else {
            indexes->Array.push(index)->ignore
            collect(i + 1)
          }
        }
      collect(0)
    }
  }
}

let composePronouns = (indexes, suggestions) =>
  switch indexes->Array.length {
  | 0 => ""
  | 1 => suggestions->Array.getUnsafe(indexes->Array.getUnsafe(0))
  | _ => indexes->Array.map(i => subjectOf(suggestions->Array.getUnsafe(i)))->Array.join("/")
  }

let togglePronoun = (value, index, suggestions) =>
  switch parsePronouns(value, suggestions) {
  | Null.Null => composePronouns([index], suggestions)
  | Value(picked) =>
    let next =
      picked->Array.includes(index) ? picked->Array.filter(i => i != index) : [...picked, index]
    composePronouns(next, suggestions)
  }

// Never include the pronouns themselves in the save metric.
type change = {action: [#remove | #add | #edit], source?: [#preset | #combined | #custom]}

let describePronounsChange = (previous, next, suggestions): option<change> => {
  let before = previous->String.trim
  let after = next->String.trim
  if before == after {
    None
  } else if after == "" {
    Some({action: #remove})
  } else {
    let source = switch parsePronouns(after, suggestions) {
    | Null.Null => #custom
    | Value(picked) => picked->Array.length > 1 ? #combined : #preset
    }
    Some({action: before == "" ? #add : #edit, source})
  }
}
