type foundMention = {value: string, index: int}

let getMentionAt = (text, cursorPos) => {
  let re = /(^|\s)@([a-z0-9.-]*)/gi
  let rec scan = () =>
    switch re->RegExp.exec(text) {
    | None => None
    | Some(result) =>
      switch result->RegExp.Result.matches {
      | [Some(space), Some(value)] =>
        let index = result->RegExp.Result.index + space->String.length
        if cursorPos >= index && cursorPos <= index + value->String.length + 1 {
          Some({value, index})
        } else {
          scan()
        }
      | _ => scan()
      }
    }
  scan()
}

let insertMentionAt = (text, cursorPos, mention) =>
  switch getMentionAt(text, cursorPos) {
  | Some(target) =>
    text->String.slice(~start=0, ~end=target.index) ++
    "@" ++
    mention ++
    " " ++
    text->String.slice(~start=target.index + target.value->String.length + 1)
  | None => text
  }
