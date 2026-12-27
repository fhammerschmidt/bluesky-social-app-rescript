import {type ReactNode} from 'react'
export {
  useRequireAltTextEnabled,
  useSetRequireAltTextEnabled,
} from './AltTextRequired'
export {useAutoplayDisabled, useSetAutoplayDisabled} from './Autoplay'
export {useHapticsDisabled, useSetHapticsDisabled} from './DisableHaptics'
export {
  useExternalEmbedsPrefs,
  useSetExternalEmbedPref,
} from './ExternalEmbedsPreferences'
export {useHiddenPosts, useHiddenPostsApi} from './HiddenPosts'
export {useLabelDefinitions} from './LabelDefinitions'
export {useLanguagePrefs, useLanguagePrefsApi} from './LanguagePreferences'
export {useSetSubtitlesEnabled, useSubtitlesEnabled} from './Subtitles'
export function Provider(props: {children?: ReactNode}): ReactNode
