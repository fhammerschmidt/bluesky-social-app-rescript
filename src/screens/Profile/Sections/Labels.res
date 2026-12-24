module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type headerProps = {
  isLabelerLoading: bool,
  labelerError: Nullable.t<unknown>,
  labelerInfo: Nullable.t<UseLabelInfo.labeler>,
  hasValues: bool,
  isSubscribed: bool,
}

let \"LabelerListHeader" = React.component((
  {isLabelerLoading, labelerError, labelerInfo, hasValues, isSubscribed}: headerProps,
) => {
  let t = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let centerStyle = Style.Array([RescriptUi.wFull, RescriptUi.alignCenter, ProfileSectionUi.py4xl])
  if isLabelerLoading {
    <Bindings.NativeView style=centerStyle>
      <AddMembersFlowUi.Loader size=#xl />
    </Bindings.NativeView>
  } else {
    switch labelerInfo {
    | Nullable.Value(labeler) if !Bindings.JsValue.isTruthy(labelerError) =>
      let creator = labeler.creator
      let isBlocking = switch creator->ProfileSectionUi.labelCreatorViewer {
      | Nullable.Value(viewer) =>
        Bindings.JsValue.isTruthy(viewer->Bindings.ProfileModeration.blocking)
      | _ => false
      }
      let descStyle = Style.Array([
        Style.Object(t.atoms.text_contrast_high),
        RescriptUi.leadingSnug,
        RescriptUi.textSm,
      ])
      let statusStyle = Style.Array([
        RescriptUi.ptXl,
        Style.Object(t.atoms.text_contrast_high),
        RescriptUi.leadingSnug,
        RescriptUi.textSm,
      ])
      <Bindings.NativeView style={Style.Array([RescriptUi.pyXl])}>
        <RescriptUi.Text style=descStyle>
          {Lingui.trans(
            Lingui.msgTag`Labels are annotations on users and content. They can be used to hide, warn, and categorize the network.`,
          )}
        </RescriptUi.Text>
        {isBlocking
          ? <Bindings.NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.gapSm,
                RescriptUi.alignCenter,
                RescriptUi.mtMd,
              ])}
            >
              {React.jsx(
                SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
                dict{
                  "size": Bindings.JsValue.toUnknown("sm"),
                  "fill": Bindings.JsValue.toUnknown(
                    t.atoms.text_contrast_medium->RescriptUi.color,
                  ),
                },
              )}
              <RescriptUi.Text style=descStyle>
                {Lingui.trans(
                  Lingui.msgTag`Blocking does not prevent this labeler from placing labels on your account.`,
                )}
              </RescriptUi.Text>
            </Bindings.NativeView>
          : React.null}
        {!hasValues
          ? <RescriptUi.Text style=statusStyle>
              {Lingui.trans(
                Lingui.msgTag`This labeler hasn't declared what labels it publishes, and may not be active.`,
              )}
            </RescriptUi.Text>
          : !isSubscribed
          ? <RescriptUi.Text style=statusStyle>
            {Lingui.trans(
              Lingui.msgTag`Subscribe to @${Lingui.Text(creator.handle)} to use these labels:`,
            )}
          </RescriptUi.Text>
          : React.null}
      </Bindings.NativeView>
    | _ =>
      let error = switch labelerError {
      | Nullable.Value(error) =>
        let msg = ProfileSectionUi.errorString(error)
        Bindings.JsValue.isTruthy(msg)
          ? msg
          : l(Lingui.msgTag`Something went wrong, please try again.`)
      | _ => l(Lingui.msgTag`Something went wrong, please try again.`)
      }
      <Bindings.NativeView style=centerStyle>
        <ErrorState error />
      </Bindings.NativeView>
    }
  }
})

module Header = {
  let make = \"LabelerListHeader"
}

type props = {
  ref: React.ref<Null.t<ProfileSectionUi.sectionRef>>,
  isLabelerLoading: bool,
  labelerInfo: Nullable.t<UseLabelInfo.labeler>,
  labelerError: Nullable.t<unknown>,
  moderationOpts: Bindings.ProfileModeration.options,
  scrollElRef: ProfileSectionUi.listRef,
  headerHeight: float,
  isFocused: bool,
  setScrollViewTag: ProfileSectionUi.tagSetter,
}

let keyExtractor = (item: UseLabelInfo.definition) => item.identifier

let \"ProfileLabelsSection" = React.component((
  {
    ref,
    isLabelerLoading,
    labelerInfo,
    labelerError,
    moderationOpts,
    scrollElRef,
    headerHeight,
    isFocused,
    setScrollViewTag,
  }: props,
) => {
  let t = RescriptUi.useTheme()
  let onScrollToTop = React.useCallback2(
    () => ProfileSectionUi.scrollToTop(scrollElRef, headerHeight),
    (scrollElRef, headerHeight),
  )
  Bindings.ReactState.useImperativeHandleEveryRender(Some(ref), () => {
    ProfileSectionUi.scrollToTop: onScrollToTop,
  })
  ProfileSectionUi.useScrollTag(isFocused, scrollElRef, setScrollViewTag)
  let isSubscribed = switch labelerInfo {
  | Nullable.Value(labeler) =>
    Moderation.isLabelerSubscribed(View(labeler), moderationOpts)->Option.isSome
  | _ => false
  }
  let labelValues = React.useMemo3(() =>
    switch labelerInfo {
    | Nullable.Value(labeler) if !isLabelerLoading && !Bindings.JsValue.isTruthy(labelerError) =>
      let defs = ProfileSectionUi.interpretLabelValueDefinitions(labeler)
      let values = ProfileSectionUi.labelValues(labeler)["labelValues"]
      values
      ->Array.filterWithIndex((v, i) => values->Array.indexOf(v) == i)
      ->Array.map(v => Moderation.lookupLabelValueDefinition(v, Nullable.make(defs)))
      ->Array.filterMap(def => def->Option.filter(ProfileSectionUi.configurable))
    | _ => []
    }
  , (labelerInfo, labelerError, isLabelerLoading))
  let numItems = labelValues->Array.length
  let renderItem = React.useCallback4(
    ({item, index}: ProfileListUi.item<UseLabelInfo.definition>) =>
      switch labelerInfo {
      | Nullable.Value(labeler) =>
        <Bindings.NativeView
          style={Style.Array([
            Style.Object(t.atoms.bg_contrast_25),
            index == 0
              ? Style.Array([
                  RescriptUi.overflowHidden,
                  Style.Object(
                    dict{
                      "borderTopLeftRadius": Bindings.JsValue.toUnknown(ProfileSectionUi.radiusMd),
                      "borderTopRightRadius": Bindings.JsValue.toUnknown(ProfileSectionUi.radiusMd),
                    },
                  ),
                ])
              : Style.False,
            index == numItems - 1
              ? Style.Array([
                  RescriptUi.overflowHidden,
                  Style.Object(
                    dict{
                      "borderBottomLeftRadius": Bindings.JsValue.toUnknown(
                        ProfileSectionUi.radiusMd,
                      ),
                      "borderBottomRightRadius": Bindings.JsValue.toUnknown(
                        ProfileSectionUi.radiusMd,
                      ),
                    },
                  ),
                ])
              : Style.False,
          ])}
        >
          {index != 0 ? <ProfileSectionUi.Divider /> : React.null}
          <ProfileSectionUi.LabelerLabelPreference
            disabled={isSubscribed ? None : Some(true)}
            labelDefinition=item
            labelerDid={labeler.creator.did}
          />
        </Bindings.NativeView>
      | _ => React.null
      },
    (labelerInfo, isSubscribed, numItems, t),
  )
  <Bindings.NativeView>
    <ProfileSectionUi.LabelList
      ref=scrollElRef
      data=labelValues
      renderItem
      keyExtractor
      contentContainerStyle=RescriptUi.pxXl
      headerOffset=headerHeight
      progressViewOffset={ProfileSectionUi.iosNumber(0.)}
      listHeaderComponent={<Header
        isLabelerLoading labelerInfo labelerError hasValues={numItems != 0} isSubscribed
      />}
      listFooterComponent={<Lists.Footer
        height={Nullable.make(headerHeight +. 180.)} style=DraftUi.borderTransparent
      />}
    />
  </Bindings.NativeView>
})

let make = \"ProfileLabelsSection"
