let \"PROFILE_BANNER_HEIGHT" = 150.
type coverProps = {gtMobile: bool, topInset: float}

let getProfileBannerSafeAreaCoverHeight = ({gtMobile, topInset}: coverProps) =>
  gtMobile ? topInset : 0.

type lightProps = {gtMobile: bool, isScreenFocused: bool, isHeaderHidden: bool}

let shouldUseProfileLightStatusBar = ({gtMobile, isScreenFocused, isHeaderHidden}: lightProps) =>
  !gtMobile && isScreenFocused && isHeaderHidden
