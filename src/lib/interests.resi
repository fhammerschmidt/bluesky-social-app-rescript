type interest = [
  | #animals
  | #art
  | #books
  | #comedy
  | #comics
  | #culture
  | #dev
  | #education
  | #finance
  | #food
  | #gaming
  | #journalism
  | #movies
  | #music
  | #nature
  | #news
  | #pets
  | #photography
  | #politics
  | #science
  | #sports
  | #tech
  | #tv
  | #writers
]

let interests: array<interest>
let popularInterests: array<interest>
let useInterestsDisplayNames: unit => dict<string>
