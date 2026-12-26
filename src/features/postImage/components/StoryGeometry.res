let width = Int.toFloat(Const.\"STORY_WIDTH")
let height = Int.toFloat(Const.\"STORY_HEIGHT")

// Keep the card and logo clear of Instagram's header and reply bar.
let safeTop = height * 0.11
let safeSide = width * 0.06
let safeBottom = height * 0.2
let safeBottomHeavy = height * 0.1
let cardWidth = Math.min(width * 0.84, width - safeSide * 2.0)
let fillWidthScale = (width - safeSide * 2.0) / cardWidth
let logoWidth = width * 0.3
let logoHeight = logoWidth * (17.0 / 64.0)
let logoGap = Math.max(logoHeight * 1.1, 56.0 / 3.0)
let minMediaScale = 0.5
