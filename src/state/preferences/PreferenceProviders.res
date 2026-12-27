let useRequireAltTextEnabled = AltTextRequired.useRequireAltTextEnabled
let useSetRequireAltTextEnabled = AltTextRequired.useSetRequireAltTextEnabled
let useAutoplayDisabled = Autoplay.useAutoplayDisabled
let useSetAutoplayDisabled = Autoplay.useSetAutoplayDisabled
let useHapticsDisabled = DisableHaptics.useHapticsDisabled
let useSetHapticsDisabled = DisableHaptics.useSetHapticsDisabled
let useExternalEmbedsPrefs = ExternalEmbedsPreferences.useExternalEmbedsPrefs
let useSetExternalEmbedPref = ExternalEmbedsPreferences.useSetExternalEmbedPref
let useHiddenPosts = HiddenPosts.useHiddenPosts
let useHiddenPostsApi = HiddenPosts.useHiddenPostsApi
let useLabelDefinitions = LabelDefinitions.useLabelDefinitions
let useLanguagePrefs = LanguagePreferences.useLanguagePrefs
let useLanguagePrefsApi = LanguagePreferences.useLanguagePrefsApi
let useSetSubtitlesEnabled = Subtitles.useSetSubtitlesEnabled
let useSubtitlesEnabled = Subtitles.useSubtitlesEnabled
type props = {children?: React.element}

@react.componentWithProps
let make = ({?children}: props) =>
  <LanguagePreferences>
    <AltTextRequired>
      <LargeAltBadge>
        <ExternalEmbedsPreferences>
          <HiddenPosts>
            <InAppBrowser>
              <DisableHaptics>
                <Autoplay>
                  <UsedStarterPacks>
                    <Subtitles>
                      <TrendingPreferences>
                        <Kawaii>{children->Option.getOr(React.null)}</Kawaii>
                      </TrendingPreferences>
                    </Subtitles>
                  </UsedStarterPacks>
                </Autoplay>
              </DisableHaptics>
            </InAppBrowser>
          </HiddenPosts>
        </ExternalEmbedsPreferences>
      </LargeAltBadge>
    </AltTextRequired>
  </LanguagePreferences>

let \"Provider" = make
