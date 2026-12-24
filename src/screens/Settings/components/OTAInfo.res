module Lingui = Bindings.Lingui

@val external dev: bool = "__DEV__"

let \"OTAInfo" = React.component((_props: SettingsScreenUi.emptyProps) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let {
    data: isAvailable,
    isPending: isPendingInfo,
    isFetching: isFetchingInfo,
    isError: isErrorInfo,
    refetch,
  } = Bindings.ReactQuery.useQueryWithStatus({
    queryKey: ["ota-info"],
    queryFn: async () => {
      let status = await Bindings.ExpoUpdates.checkForUpdateAsync()
      status.isAvailable
    },
  })
  let {
    mutate: fetchAndLaunchUpdate,
    isPending: isPendingUpdate,
  } = Bindings.ReactQuery.useActionWithErrorMutation({
    mutationFn: async () => {
      let _ = await Bindings.ExpoUpdates.fetchUpdateAsync()
      let _ = await Bindings.ExpoUpdates.reloadAsync({
        reloadScreenOptions: OtaInfoUi.splash(t.scheme),
      })
    },
    onError: error =>
      OtaInfoUi.showToast(
        "Failed to update: "->String.concat(OtaInfoUi.errorMessage(error)),
        {kind: #error},
      ),
  })
  if !Bindings.ExpoUpdates.isEnabled || dev {
    React.null
  } else {
    let available = isAvailable->Option.getOr(false)
    <SettingsList.ItemComponent>
      <SettingsList.ItemIconComponent icon=SvgIconShapes.\"Shapes_Stroke2_Corner0_Rounded" />
      <SettingsList.ItemTextComponent>
        {if available {
          Lingui.trans(Lingui.msg({message: "OTA status: Available!"}))
        } else if isErrorInfo {
          Lingui.trans(Lingui.msg({message: "OTA status: Error fetching update"}))
        } else if isPendingInfo {
          Lingui.trans(Lingui.msg({message: "OTA status: ..."}))
        } else {
          Lingui.trans(Lingui.msg({message: "OTA status: None available"}))
        }}
      </SettingsList.ItemTextComponent>
      <OtaInfoUi.Button
        label={available ? l(Lingui.msgTag`Update`) : l(Lingui.msgTag`Fetch update`)}
        disabled={isFetchingInfo || isPendingUpdate}
        variant=#solid
        size=#small
        color={available ? #primary : #secondary_inverted}
        onPress={() => {
          if !isFetchingInfo && !isPendingUpdate {
            if available {
              fetchAndLaunchUpdate()
            } else {
              refetch()->ignore
            }
          }
        }}
      >
        {available
          ? <BadgeUi.ButtonText>{Lingui.trans(Lingui.msg({message: "Update"}))}</BadgeUi.ButtonText>
          : <OtaInfoUi.ButtonIcon
              icon={isFetchingInfo
                ? SettingsUtilityUi.loaderIcon
                : SvgIconArrowRotate.\"ArrowRotateCounterClockwise_Stroke2_Corner0_Rounded"}
            />}
      </OtaInfoUi.Button>
    </SettingsList.ItemComponent>
  }
})
