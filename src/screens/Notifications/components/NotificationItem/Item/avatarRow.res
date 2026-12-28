let previewAvatarSize = 28.0
let avatarGap = RescriptUi.tokenSpaceSm
let togglePaddingEnd = 8.0
let chevronSize = 10.0
let countGap = RescriptUi.tokenSpaceXs
let countCharWidth = 10.0

type fitOptions = {
  width: float,
  resolved: float,
  total: float,
  hasToggle: bool,
  formatRemaining: float => string,
}

// Reserve the exact space used by the remaining-count label and toggle.
let fitAvatarCount = ({width, resolved, total, hasToggle, formatRemaining}: fitOptions) => {
  let perAvatar = previewAvatarSize + avatarGap
  let chevronOnly = chevronSize + togglePaddingEnd
  if !hasToggle {
    let fit = Math.floor((width + avatarGap) / perAvatar)
    Math.min(Math.max(fit, 0.0), resolved)
  } else if resolved >= total && resolved * perAvatar + chevronOnly <= width {
    resolved
  } else {
    let rec fit = count =>
      if count > 0.0 {
        let label = formatRemaining(total - count)
        let toggle = Int.toFloat(String.length(label)) * countCharWidth + countGap + chevronOnly
        if count * perAvatar + toggle <= width {
          count
        } else {
          fit(count - 1.0)
        }
      } else {
        0.0
      }
    fit(Math.min(resolved, total - 1.0))
  }
}
