type half = [#first | #second]
let featuredHalfMin = 3
let featuredHalfMax = 5

// The feed gets the middle item of an odd count. Hide either half if it
// cannot fill three carousel slots, and show at most five.
let getFeaturedAppsHalf = (apps: array<UseAtmosphereAppsQuery.app>, half: half) => {
  let middle = Float.toInt(Math.ceil(Int.toFloat(Array.length(apps)) / 2.0))
  let share = switch half {
  | #first => Array.slice(apps, ~start=0, ~end=middle)
  | #second => Array.slice(apps, ~start=middle)
  }
  Array.length(share) < featuredHalfMin ? [] : Array.slice(share, ~start=0, ~end=featuredHalfMax)
}
