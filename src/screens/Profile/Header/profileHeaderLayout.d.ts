export const PROFILE_BANNER_HEIGHT: number
export function getProfileBannerSafeAreaCoverHeight(props: {
  gtMobile: boolean
  topInset: number
}): number
export function shouldUseProfileLightStatusBar(props: {
  gtMobile: boolean
  isScreenFocused: boolean
  isHeaderHidden: boolean
}): boolean
