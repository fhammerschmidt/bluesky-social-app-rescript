import {Provider as AltTextRequiredProvider} from './AltTextRequired'
import {Provider as AutoplayProvider} from './Autoplay'
import {Provider as DisableHapticsProvider} from './DisableHaptics'
import {Provider as ExternalEmbedsProvider} from './ExternalEmbedsPreferences'
import {Provider as HiddenPostsProvider} from './HiddenPosts'
import {Provider as InAppBrowserProvider} from './InAppBrowser'
import {Provider as KawaiiProvider} from './Kawaii'
import {Provider as LanguagesProvider} from './languages'
import {Provider as LargeAltBadgeProvider} from './LargeAltBadge'
import {Provider as SubtitlesProvider} from './Subtitles'
import {Provider as TrendingSettingsProvider} from './TrendingPreferences'
import {Provider as UsedStarterPacksProvider} from './UsedStarterPacks'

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
export {useLabelDefinitions} from './label-defs'
export {useLanguagePrefs, useLanguagePrefsApi} from './languages'
export {useSetSubtitlesEnabled, useSubtitlesEnabled} from './Subtitles'

export function Provider({children}: React.PropsWithChildren<{}>) {
  return (
    <LanguagesProvider>
      <AltTextRequiredProvider>
        <LargeAltBadgeProvider>
          <ExternalEmbedsProvider>
            <HiddenPostsProvider>
              <InAppBrowserProvider>
                <DisableHapticsProvider>
                  <AutoplayProvider>
                    <UsedStarterPacksProvider>
                      <SubtitlesProvider>
                        <TrendingSettingsProvider>
                          <KawaiiProvider>{children}</KawaiiProvider>
                        </TrendingSettingsProvider>
                      </SubtitlesProvider>
                    </UsedStarterPacksProvider>
                  </AutoplayProvider>
                </DisableHapticsProvider>
              </InAppBrowserProvider>
            </HiddenPostsProvider>
          </ExternalEmbedsProvider>
        </LargeAltBadgeProvider>
      </AltTextRequiredProvider>
    </LanguagesProvider>
  )
}
