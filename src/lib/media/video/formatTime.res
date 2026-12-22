/**
 * Formats a duration in seconds as minutes and seconds for video controls and
 * related UI.
 */
let formatTime = time =>
  if time->Float.isNaN {
    "--"
  } else {
    let time = Math.round(time)
    let minutes = Math.floor(time /. 60.)
    let seconds = Float.mod(time, 60.)->String.make->String.padStart(2, "0")
    `${String.make(minutes)}:${seconds}`
  }
