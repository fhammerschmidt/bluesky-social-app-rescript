type descriptor =
  | Following
  | DefaultFollowing
  | Author({actor: string, filter: option<string>})
  | Likes(string)
  | Custom(string)
  | List(string)
  | Posts(array<string>)
  | Demo

let parse: string => descriptor

let root: string
