// Local appview stand-in, matching the existing TS poll view until its lexicon lands.
type optionView = {index: float, text: string, voteCount: float}
type viewer = {votedOption?: float, isCreator: bool}

type t = {
  uri: string,
  options: array<optionView>,
  totalVotes: float,
  endsAt: string,
  closedAt?: string,
  theme?: string,
  viewer: viewer,
}
