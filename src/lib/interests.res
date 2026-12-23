module Lingui = Bindings.Lingui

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

let interests: array<interest> = [
  #animals,
  #art,
  #books,
  #comedy,
  #comics,
  #culture,
  #dev,
  #education,
  #finance,
  #food,
  #gaming,
  #journalism,
  #movies,
  #music,
  #nature,
  #news,
  #pets,
  #photography,
  #politics,
  #science,
  #sports,
  #tech,
  #tv,
  #writers,
]

// Most popular selected interests.
let popularInterests: array<interest> = [
  #art,
  #gaming,
  #sports,
  #comics,
  #music,
  #politics,
  #photography,
  #science,
  #news,
]

let useInterestsDisplayNames = () => {
  let translate = Lingui.useLingui().translate
  React.useMemo1(() =>
    dict{
      "animals": translate(Lingui.msg({message: "Animals"})),
      "art": translate(Lingui.msg({message: "Art"})),
      "books": translate(Lingui.msg({message: "Books"})),
      "comedy": translate(Lingui.msg({message: "Comedy"})),
      "comics": translate(Lingui.msg({message: "Comics"})),
      "culture": translate(Lingui.msg({message: "Culture"})),
      "dev": translate(Lingui.msg({message: "Software Dev"})),
      "education": translate(Lingui.msg({message: "Education"})),
      "finance": translate(Lingui.msg({message: "Finance"})),
      "food": translate(Lingui.msg({message: "Food"})),
      "gaming": translate(Lingui.msg({message: "Video Games"})),
      "journalism": translate(Lingui.msg({message: "Journalism"})),
      "movies": translate(Lingui.msg({message: "Movies"})),
      "music": translate(Lingui.msg({message: "Music"})),
      "nature": translate(Lingui.msg({message: "Nature"})),
      "news": translate(Lingui.msg({message: "News"})),
      "pets": translate(Lingui.msg({message: "Pets"})),
      "photography": translate(Lingui.msg({message: "Photography"})),
      "politics": translate(Lingui.msg({message: "Politics"})),
      "science": translate(Lingui.msg({message: "Science"})),
      "sports": translate(Lingui.msg({message: "Sports"})),
      "tech": translate(Lingui.msg({message: "Tech"})),
      "tv": translate(Lingui.msg({message: "TV"})),
      "writers": translate(Lingui.msg({message: "Writers"})),
    }
  , [translate])
}
