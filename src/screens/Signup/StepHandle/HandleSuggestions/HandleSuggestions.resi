type props = {
  suggestions: array<HandleAvailability.suggestion>,
  onSelect: HandleAvailability.suggestion => unit,
  sift: Sift.t,
}

let make: React.component<props>
let \"HandleSuggestions": React.component<props>
