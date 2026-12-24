module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let clearImageCache = async () => {
  let freeSpaceBefore = Bindings.ExpoFileSystem.availableDiskSpace
  // Reclaim full-resolution picker/manipulator and compressed-upload leftovers.
  SettingsUtilityUi.purgeTemporaryImageFiles()
  SettingsUtilityUi.purgeCompressedVideos()
  (await Bindings.ExpoImage.clearDiskCache())->ignore
  let freeSpaceAfter = Bindings.ExpoFileSystem.availableDiskSpace
  (freeSpaceBefore -. freeSpaceAfter) *. -1.
}

let link = (to, label, icon, title) =>
  <SettingsList.LinkItemComponent to={SettingsList.Path(to)} label>
    <SettingsList.ItemIconComponent icon />
    <SettingsList.ItemTextComponent>{title}</SettingsList.ItemTextComponent>
  </SettingsList.LinkItemComponent>

type props = {key?: string}

let \"AboutSettingsScreen" = React.component((_props: props) => {
  let {translate: l, i18n} = Lingui.useLingui()
  let (devModeEnabled, setDevModeEnabled) = SettingsUtilityUi.useDevMode()
  let (demoModeEnabled, setDemoModeEnabled) = SettingsUtilityUi.useDemoMode()
  let sendErrorReportControl = DraftUi.usePromptControl()
  let {
    mutate: onClearImageCache,
    isPending: isClearingImageCache,
  } = Bindings.ReactQuery.useSimpleActionMutation({
    mutationFn: clearImageCache,
    onSuccess: sizeDiffBytes =>
      SettingsUtilityUi.showToast(
        SettingsUtilityUi.isAndroid
          ? l(
              Lingui.msg({
                message: Lingui.macroTemplate`Image cache cleared, freed ${Lingui.Text(
                  i18n->Lingui.numberWithUnit(
                    Math.abs(sizeDiffBytes /. 1024. /. 1024.),
                    {notation: #compact, style: #unit, unit: "megabyte"},
                  ),
                )}`,
                comment: "Android-only toast message which includes amount of space freed using localized number formatting",
              }),
            )
          : l(Lingui.msgTag`Image cache cleared`),
      ),
  })
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "About"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        {link(
          "https://bsky.social/about/support/tos",
          l(Lingui.msgTag`Terms of Service`),
          SvgIconNewspaper.\"Newspaper_Stroke2_Corner2_Rounded",
          Lingui.trans(Lingui.msg({message: "Terms of Service"})),
        )}
        {link(
          "https://bsky.social/about/support/privacy-policy",
          l(Lingui.msgTag`Privacy Policy`),
          SvgIconNewspaper.\"Newspaper_Stroke2_Corner2_Rounded",
          Lingui.trans(Lingui.msg({message: "Privacy Policy"})),
        )}
        {link(
          SettingsUtilityUi.statusPageUrl,
          l(Lingui.msgTag`Status Page`),
          SvgIconGlobe.\"Globe_Stroke2_Corner0_Rounded",
          Lingui.trans(Lingui.msg({message: "Status Page"})),
        )}
        <SettingsList.DividerComponent />
        {link(
          "/sys/log",
          l(Lingui.msgTag`System log`),
          SvgIconCodeLines.\"CodeLines_Stroke2_Corner2_Rounded",
          Lingui.trans(Lingui.msg({message: "System log"})),
        )}
        <SettingsList.PressableItemComponent
          onPress={() => sendErrorReportControl->BadgeUi.openDialog}
          label={l(Lingui.msgTag`Send error report`)}
        >
          <SettingsList.ItemIconComponent icon=SvgIconBubble.\"Bubbles_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Send error report"}))}
          </SettingsList.ItemTextComponent>
        </SettingsList.PressableItemComponent>
        {SettingsUtilityUi.isNative
          ? <SettingsList.PressableItemComponent
              onPress={() => onClearImageCache()}
              label={l(Lingui.msgTag`Clear image cache`)}
              disabled=isClearingImageCache
            >
              <SettingsList.ItemIconComponent
                icon=SvgIconBroomSparkle.\"BroomSparkle_Stroke2_Corner2_Rounded"
              />
              <SettingsList.ItemTextComponent>
                {Lingui.trans(Lingui.msg({message: "Clear image cache"}))}
              </SettingsList.ItemTextComponent>
              {isClearingImageCache
                ? <SettingsList.ItemIconComponent icon=SettingsUtilityUi.loaderIcon />
                : React.null}
            </SettingsList.PressableItemComponent>
          : React.null}
        <SettingsList.PressableItemComponent
          label={l(Lingui.msgTag`Version ${Lingui.Text(SettingsUtilityUi.appVersion)}`)}
          accessibilityHint={l(Lingui.msgTag`Copies build version to clipboard`)}
          onLongPress={() => {
            let newDevModeEnabled = !devModeEnabled
            setDevModeEnabled(newDevModeEnabled)
            SettingsUtilityUi.showToast(
              newDevModeEnabled
                ? l(Lingui.msg({message: "Developer mode enabled", context: "toast"}))
                : l(Lingui.msg({message: "Developer mode disabled", context: "toast"})),
            )
          }}
          onPress={() => {
            Bindings.ExpoClipboard.setStringAsync(
              `Build version: ${SettingsUtilityUi.appVersion}; Bundle info: ${SettingsUtilityUi.appMetadata}; Bundle date: ${Bindings.JsValue.toString(
                  SettingsUtilityUi.bundleDate,
                )}; Platform: ${Bindings.NativeApi.Platform.os}; Platform version: ${Bindings.JsValue.toString(
                  Bindings.NativeApi.platformVersion,
                )}; Device ID: ${SettingsUtilityUi.getDeviceId()
                ->Nullable.toOption
                ->Option.getOr("N/A")}`,
            )->ignore
            SettingsUtilityUi.showToast(l(Lingui.msgTag`Copied build version to clipboard`))
          }}
        >
          <SettingsList.ItemIconComponent icon=SvgIconWrench.\"Wrench_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msgTag`Version ${Lingui.Text(SettingsUtilityUi.appVersion)}`)}
          </SettingsList.ItemTextComponent>
          <SettingsList.BadgeTextComponent>
            {React.string(SettingsUtilityUi.appMetadata)}
          </SettingsList.BadgeTextComponent>
        </SettingsList.PressableItemComponent>
        {devModeEnabled
          ? <>
              <SettingsUtilityUi.OTAInfo />
              {SettingsUtilityUi.isIos
                ? <SettingsList.PressableItemComponent
                    onPress={() => {
                      let newDemoModeEnabled = !demoModeEnabled
                      setDemoModeEnabled(newDemoModeEnabled)
                      SettingsUtilityUi.showToast(
                        "Demo mode " ++ (newDemoModeEnabled ? "enabled" : "disabled"),
                      )
                    }}
                    label={demoModeEnabled ? "Disable demo mode" : "Enable demo mode"}
                    disabled=isClearingImageCache
                  >
                    <SettingsList.ItemIconComponent
                      icon=SvgIconAtom.\"Atom_Stroke2_Corner0_Rounded"
                    />
                    <SettingsList.ItemTextComponent>
                      {React.string(demoModeEnabled ? "Disable demo mode" : "Enable demo mode")}
                    </SettingsList.ItemTextComponent>
                  </SettingsList.PressableItemComponent>
                : React.null}
            </>
          : React.null}
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
    <SettingsUtilityUi.SendErrorReportDialog control=sendErrorReportControl />
  </SettingsScreenUi.Screen>
})
