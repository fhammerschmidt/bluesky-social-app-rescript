module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration
module UI = ModerationScreenUi

module ErrorState = {
  @react.component
  let make = (~error: string) => {
    let t = RescriptUi.useTheme()
    <Bindings.NativeView style={Style.Array([RescriptUi.pXl])}>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.leadingNormal,
          RescriptUi.pbMd,
          Style.Object(t.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(
          Lingui.msgTag`Hmmmm, it seems we're having trouble loading this data. See below for more details. If this issue persists, please contact us.`,
        )}
      </RescriptUi.Text>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.relative,
          RescriptUi.pyMd,
          RescriptUi.pxLg,
          RescriptUi.roundedMd,
          RescriptUi.mb2xl,
          Style.Object(t.atoms.bg_contrast_25),
        ])}
      >
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingNormal])}>
          {React.string(error)}
        </RescriptUi.Text>
      </Bindings.NativeView>
    </Bindings.NativeView>
  }
}

module SubItem = {
  type props = {title: string, icon: TEMPLATE.icon, badge?: float, style?: Style.t}
  @get external rawStyle: props => Style.t = "style"

  let make = React.component((props: props) => {
    let {title, icon, ?badge} = props
    let t = RescriptUi.useTheme()
    let {translate: l, i18n} = Lingui.useLingui()
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.justifyBetween,
        RescriptUi.pLg,
        RescriptUi.gapSm,
        rawStyle(props),
      ])}
    >
      <Bindings.NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}
      >
        {React.jsx(
          icon,
          dict{
            "size": JsValue.toUnknown("md"),
            "style": JsValue.toUnknown([t.atoms.text_contrast_medium]),
          },
        )}
        <RescriptUi.Text style={Style.Array([RescriptUi.textSm, RescriptUi.fontSemiBold])}>
          {React.string(title)}
        </RescriptUi.Text>
      </Bindings.NativeView>
      <Bindings.NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}
      >
        {switch badge {
        | Some(badge) if JsValue.isTruthy(badge) =>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.roundedLg,
              RescriptUi.alignCenter,
              RescriptUi.justifyCenter,
              RescriptUi.pxSm,
              Style.Object(
                dict{
                  "minWidth": JsValue.toUnknown(24),
                  "height": JsValue.toUnknown(24),
                  "backgroundColor": JsValue.toUnknown(t.palette.primary_500),
                },
              ),
            ])}
          >
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.textXs,
                RescriptUi.fontSemiBold,
                Style.Object(
                  dict{
                    "color": JsValue.toUnknown(RescriptUi.white(t.palette)),
                    "fontVariant": JsValue.toUnknown(["tabular-nums"]),
                  },
                ),
              ])}
            >
              {React.string(
                badge >= SettingsList.unreadNotificationCap
                  ? l(
                      Lingui.msg({
                        message: Lingui.macroTemplate`${Lingui.Text(
                          Lingui.number(i18n, SettingsList.unreadNotificationCap - 1.0),
                        )}+ updates`,
                        comment: "Displayed when the number of notifications exceeds the cap – for example, 99+ notifications",
                      }),
                    )
                  : Lingui.pluralText(badge, {one: "# update", other: "# updates"}),
              )}
            </RescriptUi.Text>
          </Bindings.NativeView>
        | _ => React.null
        }}
        {React.jsx(
          SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("sm"),
            "style": JsValue.toUnknown([RescriptUi.textContrastLow(t.atoms)]),
          },
        )}
      </Bindings.NativeView>
    </Bindings.NativeView>
  })
}

let hoverStyle = (state: RescriptUi.interaction, atoms: RescriptUi.themeAtoms) =>
  state.hovered || state.pressed
    ? Style.Array([Style.Object(RescriptUi.bgContrast50(atoms))])
    : Style.False

let subLink = (~label, ~testID, ~to, ~title, ~icon, ~atoms) =>
  <UI.RenderLink label testID to>
    {state => <SubItem title={title()} icon style={Style.Array([hoverStyle(state, atoms)])} />}
  </UI.RenderLink>

let header = (~text, ~atoms: RescriptUi.themeAtoms, ~kind) => {
  let style = switch kind {
  | #tools => [
      RescriptUi.textMd,
      RescriptUi.fontSemiBold,
      RescriptUi.pbMd,
      Style.Object(atoms.text_contrast_high),
    ]
  | #filters => [
      RescriptUi.pt2xl,
      RescriptUi.pbMd,
      RescriptUi.textMd,
      RescriptUi.fontSemiBold,
      Style.Object(atoms.text_contrast_high),
    ]
  | #advanced => [
      RescriptUi.textMd,
      RescriptUi.fontSemiBold,
      RescriptUi.pt2xl,
      RescriptUi.pbMd,
      Style.Object(atoms.text_contrast_high),
    ]
  }
  <RescriptUi.Text style={Style.Array(style)}>{text}</RescriptUi.Text>
}

let globalPref = id =>
  React.jsx(LabelPreference.\"GlobalLabelPreference", {labelDefinition: UI.labelAt(UI.labels, id)})

let renderLabeler = (labeler, index, count, atoms) => {
  let key = Profile.did(Profile.labelerCreator(labeler))
  let render = state => {
    let creator = Profile.labelerCreator(labeler)
    let style = Style.Array([
      index == 0
        ? Style.Object(
            dict{
              "borderTopLeftRadius": JsValue.toUnknown(UI.roundedSmRadius),
              "borderTopRightRadius": JsValue.toUnknown(UI.roundedSmRadius),
            },
          )
        : Style.False,
      index == count - 1
        ? Style.Object(
            dict{
              "borderBottomLeftRadius": JsValue.toUnknown(UI.roundedSmRadius),
              "borderBottomRightRadius": JsValue.toUnknown(UI.roundedSmRadius),
            },
          )
        : Style.False,
      hoverStyle(state, atoms),
    ])
    let avatar = React.jsx(LabelingServiceCard.\"Avatar", {avatar: Profile.avatar(creator)})
    let title = React.jsx(
      LabelingServiceCard.\"Title",
      {
        value: Moderation.getLabelingServiceTitle({
          displayName: Profile.displayName(creator)->Nullable.fromOption,
          handle: Profile.handle(creator),
        }),
      },
    )
    let description = React.jsx(
      LabelingServiceCard.\"Description",
      {value: ?Profile.description(creator), handle: Profile.handle(creator)},
    )
    let regional = UI.isNonConfigurableModerationAuthority(Profile.did(creator))
      ? React.jsx(LabelingServiceCard.\"RegionalNotice", {})
      : Bindings.ReactElements.falseNode
    let content = React.jsxs(
      LabelingServiceCard.\"Content",
      {children: React.array([title, description, regional])},
    )
    React.jsxs(LabelingServiceCard.\"Outer", {style, children: React.array([avatar, content])})
  }
  let divider = index != 0 ? Bindings.ReactElements.Element(<ProfileSectionUi.Divider />) : False
  let link = React.jsx(
    LabelingServiceCard.\"Link",
    {labeler, children: Bindings.ReactElements.RenderChild.renderer(render)},
  )
  React.jsxsKeyed(Bindings.ReactElements.fragment, {children: [divider, Element(link)]}, ~key, ())
}

type innerProps = {preferences: UI.preferences}

let \"ModerationScreenInner" = React.component(({preferences}: innerProps) => {
  let {translate: l} = Lingui.useLingui()
  let t = RescriptUi.useTheme()
  let {gtMobile} = ModerationDialogUi.useBreakpoints()
  let {mutedWordsDialogControl} = UI.useGlobalDialogsControlContext()
  let unreadCountQuery = ModerationInboxQueries.useModerationInboxUnreadCountQuery()
  let {
    isLoading: isLabelersLoading,
    data: rawLabelers,
    error: labelersError,
  } = UI.useMyLabelersQuery()
  let {mutateAsync: removeLabelers, isPending: isRemovingLabelers} = UI.useRemoveLabelersMutation()
  let aa = UI.useAgeAssurance()
  let isBirthdateUpdateAllowed = UI.useIsBirthdateUpdateAllowed()
  let aaCopy = UI.useAgeAssuranceCopy()
  let subscribedDids = preferences.moderationPrefs.labelers->Array.map(labeler => labeler.did)
  let returnedDids =
    rawLabelers
    ->Nullable.toOption
    ->Option.map(labelers =>
      labelers->Array.map(labeler => Profile.did(Profile.labelerCreator(labeler)))
    )
    ->Option.getOr([])
    ->Set.fromArray
  let unavailableDids =
    subscribedDids->Array.filter(did =>
      !Set.has(returnedDids, did) &&
      !Moderation.isAppLabeler(Moderation.Did(did)) &&
      !UI.isNonConfigurableModerationAuthority(did)
    )
  let handleCleanup = Bindings.NativeControl.createAwaitGuard(
    _ => removeLabelers({dids: unavailableDids}),
    () =>
      RescriptUi.Toast.show(
        React.string(l(Lingui.msgTag`Removed unavailable services`)),
        {kind: #success},
      ),
    reason =>
      UI.logSafeError(
        "Failed to remove unavailable labelers",
        {safeMessage: Bindings.JsPromise.rawMessage(reason)},
      ),
  )
  let {
    mutateAsync: setAdultContentPref,
    variables: optimisticAdultContent,
  } = UI.usePreferencesSetAdultContentMutation()
  let adultContentEnabled = switch optimisticAdultContent {
  | Nullable.Value(pref) if JsValue.isTruthy(pref) => JsValue.isTruthy(pref.enabled)
  | _ => JsValue.isTruthy(preferences.moderationPrefs.adultContentEnabled)
  }
  let adultContentUIDisabledOnIOS = UI.isIos && !adultContentEnabled
  let adultContentUIDisabled = adultContentUIDisabledOnIOS || aa.flags.adultContentDisabled
  let adultContentEnabled = adultContentEnabled && !aa.flags.adultContentDisabled
  let onToggleAdultContentEnabled = React.useCallback1(
    Bindings.NativeControl.createAwaitGuard(
      selected => setAdultContentPref({enabled: selected}),
      () => (),
      reason =>
        UI.logMessageError(
          "Failed to set adult content pref",
          {message: Bindings.JsPromise.rawMessage(reason)},
        ),
    ),
    [setAdultContentPref],
  )
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.pt2xl,
      RescriptUi.pxLg,
      gtMobile ? RescriptUi.px2xl : Style.False,
    ])}
  >
    {aa.flags.isDeclaredUnderAdultAge && isBirthdateUpdateAllowed
      ? <Bindings.NativeView style={Style.Array([RescriptUi.pb2xl])}>
          <UI.Tip kind=#tip style={Style.Array([RescriptUi.pbMd])}>
            {Lingui.transWithComponents(
              Lingui.msg({
                message: "Your declared age is under 18. Some settings below may be disabled. If this was a mistake, you may edit your birthdate in your <0>account settings</0>.",
              }),
              dict{
                "0": <UI.AccountLink
                  to="/settings/account" label={l(Lingui.msgTag`Go to account settings`)}
                >
                  {React.null}
                </UI.AccountLink>,
              },
            )}
          </UI.Tip>
        </Bindings.NativeView>
      : Bindings.ReactElements.falseNode}
    <UI.RenderLink
      label={l(Lingui.msgTag`View your moderation inbox`)}
      testID="moderationInboxBtn"
      to="/moderation/inbox"
      style={Style.Array([RescriptUi.mb2xl, RescriptUi.roundedMd, RescriptUi.overflowHidden])}
    >
      {state =>
        <SubItem
          title={l(Lingui.msgTag`Moderation inbox`)}
          icon=SvgIconInbox.\"Inbox_Stroke2_Corner2_Rounded"
          badge=?{Nullable.toOption(unreadCountQuery.data)->Option.map(data =>
            data.unreadCounts.total
          )}
          style={Style.Array([Style.Object(t.atoms.bg_contrast_25), hoverStyle(state, t.atoms)])}
        />}
    </UI.RenderLink>
    {header(~text=Lingui.trans(Lingui.msgTag`Moderation tools`), ~atoms=t.atoms, ~kind=#tools)}
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.roundedMd,
        RescriptUi.overflowHidden,
        Style.Object(t.atoms.bg_contrast_25),
      ])}
    >
      {subLink(
        ~label=l(Lingui.msgTag`View your default post interaction settings`),
        ~testID="interactionSettingsBtn",
        ~to="/moderation/interaction-settings",
        ~title=() => l(Lingui.msgTag`Interaction settings`),
        ~icon=SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded",
        ~atoms=t.atoms,
      )}
      <ProfileSectionUi.Divider />
      <UI.RenderButton
        testID="mutedWordsBtn"
        label={l(Lingui.msgTag`Open muted words and tags settings`)}
        onPress={() => BadgeUi.openDialog(mutedWordsDialogControl)}
      >
        {state =>
          <SubItem
            title={l(Lingui.msgTag`Muted words & tags`)}
            icon=SvgIconFilter.\"Filter_Stroke2_Corner0_Rounded"
            style={Style.Array([hoverStyle(state, t.atoms)])}
          />}
      </UI.RenderButton>
      <ProfileSectionUi.Divider />
      {subLink(
        ~label=l(Lingui.msgTag`View your moderation lists`),
        ~testID="moderationlistsBtn",
        ~to="/moderation/modlists",
        ~title=() => l(Lingui.msgTag`Moderation lists`),
        ~icon=SvgIconGroup.\"Group3_Stroke2_Corner0_Rounded",
        ~atoms=t.atoms,
      )}
      <ProfileSectionUi.Divider />
      {subLink(
        ~label=l(Lingui.msgTag`View your muted accounts`),
        ~testID="mutedAccountsBtn",
        ~to="/moderation/muted-accounts",
        ~title=() => l(Lingui.msgTag`Muted accounts`),
        ~icon=SvgIconPerson.\"Person_Stroke2_Corner0_Rounded",
        ~atoms=t.atoms,
      )}
      <ProfileSectionUi.Divider />
      {subLink(
        ~label=l(Lingui.msgTag`View your blocked accounts`),
        ~testID="blockedAccountsBtn",
        ~to="/moderation/blocked-accounts",
        ~title=() => l(Lingui.msgTag`Blocked accounts`),
        ~icon=SvgIconCircleBanSign.\"CircleBanSign_Stroke2_Corner0_Rounded",
        ~atoms=t.atoms,
      )}
      <ProfileSectionUi.Divider />
      {subLink(
        ~label=l(Lingui.msgTag`Manage verification settings`),
        ~testID="verificationSettingsBtn",
        ~to="/moderation/verification-settings",
        ~title=() => l(Lingui.msgTag`Verification settings`),
        ~icon=SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded",
        ~atoms=t.atoms,
      )}
    </Bindings.NativeView>
    {header(~text=Lingui.trans(Lingui.msgTag`Content filters`), ~atoms=t.atoms, ~kind=#filters)}
    <UI.AgeAdmonition style={Style.Array([RescriptUi.pbMd])}>
      {React.string(aaCopy.notice)}
    </UI.AgeAdmonition>
    <Bindings.NativeView style={Style.Array([RescriptUi.gapMd])}>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.wFull,
          RescriptUi.roundedMd,
          RescriptUi.overflowHidden,
          Style.Object(t.atoms.bg_contrast_25),
        ])}
      >
        {aa.state.access === aa.access["Full"]
          ? <>
              <Bindings.NativeView
                style={Style.Array([
                  RescriptUi.pyLg,
                  RescriptUi.pxLg,
                  RescriptUi.flexRow,
                  RescriptUi.alignCenter,
                  RescriptUi.justifyBetween,
                  adultContentUIDisabled
                    ? Style.Object(dict{"opacity": JsValue.toUnknown(0.5)})
                    : Style.False,
                ])}
              >
                <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.fontSemiBold,
                    Style.Object(t.atoms.text_contrast_high),
                  ])}
                >
                  {Lingui.trans(Lingui.msgTag`Enable adult content`)}
                </RescriptUi.Text>
                <SettingsScreenUi.Toggle.Item
                  label={l(Lingui.msgTag`Toggle to enable or disable adult content`)}
                  disabled=adultContentUIDisabled
                  name="adultContent"
                  value=adultContentEnabled
                  onChange={selected => onToggleAdultContentEnabled(selected)->ignore}
                >
                  <Bindings.NativeView
                    style={Style.Array([
                      RescriptUi.flexRow,
                      RescriptUi.alignCenter,
                      RescriptUi.gapSm,
                    ])}
                  >
                    <RescriptUi.Text
                      style={Style.Array([Style.Object(t.atoms.text_contrast_medium)])}
                    >
                      {adultContentEnabled
                        ? Lingui.trans(Lingui.msgTag`Enabled`)
                        : Lingui.trans(Lingui.msgTag`Disabled`)}
                    </RescriptUi.Text>
                    <UI.Switch />
                  </Bindings.NativeView>
                </SettingsScreenUi.Toggle.Item>
              </Bindings.NativeView>
              {adultContentUIDisabledOnIOS
                ? <Bindings.NativeView style={Style.Array([RescriptUi.pbLg, RescriptUi.pxLg])}>
                    <RescriptUi.Text>
                      {Lingui.transWithComponents(
                        Lingui.msg({
                          message: "Adult content can only be enabled via the Web at <0>bsky.app</0>.",
                        }),
                        dict{
                          "0": <UI.ExternalLink
                            label={l(Lingui.msgTag`The Bluesky web application`)}
                            to=""
                            onPress={evt => {
                              BadgeUi.preventDefault(evt)
                              Bindings.NativeApi.Linking.openURL("https://bsky.app/")->ignore
                              false
                            }}
                          >
                            {React.null}
                          </UI.ExternalLink>,
                        },
                      )}
                    </RescriptUi.Text>
                  </Bindings.NativeView>
                : Bindings.ReactElements.falseNode}
              {adultContentEnabled
                ? <>
                    <ProfileSectionUi.Divider />
                    {globalPref("porn")}
                    <ProfileSectionUi.Divider />
                    {globalPref("sexual")}
                    <ProfileSectionUi.Divider />
                    {globalPref("graphic-media")}
                    <ProfileSectionUi.Divider />
                    {globalPref("nudity")}
                  </>
                : Bindings.ReactElements.falseNode}
            </>
          : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
    </Bindings.NativeView>
    {header(~text=Lingui.trans(Lingui.msgTag`Advanced`), ~atoms=t.atoms, ~kind=#advanced)}
    {Array.length(unavailableDids) > 0
      ? <SettingsAccountUi.Admonition.Outer kind=#tip style={Style.Array([RescriptUi.mbMd])}>
          <SettingsAccountUi.Admonition.Row>
            <SettingsAccountUi.Admonition.Icon />
            <SettingsAccountUi.Admonition.Content>
              <SettingsAccountUi.Admonition.Text>
                {Lingui.trans(
                  Lingui.msgTag`Some moderation services in your list are no longer available.`,
                )}
              </SettingsAccountUi.Admonition.Text>
            </SettingsAccountUi.Admonition.Content>
            <UI.CleanupButton
              color=#primary_subtle
              label={l(Lingui.msgTag`Remove unavailable moderation services`)}
              onPress=handleCleanup
              disabled=isRemovingLabelers
            >
              <ModerationDialogUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Remove`)}
              </ModerationDialogUi.ButtonText>
              {isRemovingLabelers
                ? <ModerationDialogUi.ButtonIcon icon=ModerationDialogUi.loaderIcon />
                : Bindings.ReactElements.falseNode}
            </UI.CleanupButton>
          </SettingsAccountUi.Admonition.Row>
        </SettingsAccountUi.Admonition.Outer>
      : Bindings.ReactElements.falseNode}
    {if isLabelersLoading {
      <Bindings.NativeView
        style={Style.Array([RescriptUi.wFull, RescriptUi.alignCenter, RescriptUi.pLg])}
      >
        <SettingsActivityUi.Loader size=#xl />
      </Bindings.NativeView>
    } else {
      switch rawLabelers {
      | Nullable.Value(labelers)
        if !JsValue.isTruthy(labelersError) && JsValue.isTruthy(labelers) =>
        <Bindings.NativeView
          style={Style.Array([RescriptUi.roundedSm, Style.Object(t.atoms.bg_contrast_25)])}
        >
          {React.array(
            labelers->Array.mapWithIndex((labeler, index) =>
              renderLabeler(labeler, index, Array.length(labelers), t.atoms)
            ),
          )}
        </Bindings.NativeView>
      | _ =>
        <Bindings.NativeView
          style={Style.Array([
            RescriptUi.pLg,
            RescriptUi.roundedSm,
            Style.Object(t.atoms.bg_contrast_25),
          ])}
        >
          <RescriptUi.Text>
            {Lingui.trans(
              Lingui.msgTag`We were unable to load your configured labelers at this time.`,
            )}
          </RescriptUi.Text>
        </Bindings.NativeView>
      }
    }}
    <Bindings.NativeView style={Style.Object(dict{"height": JsValue.toUnknown(150)})} />
  </Bindings.NativeView>
})

type screenProps = {}

let \"ModerationScreen" = React.component((_props: screenProps) => {
  let {translate: l} = Lingui.useLingui()
  let {isLoading, error, data: preferences} = UI.usePreferencesQuery()
  <SettingsScreenUi.Screen testID="moderationScreen">
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msgTag`Moderation`)}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      {isLoading
        ? <Lists.Placeholder isLoading=true sideBorders={Nullable.make(false)} />
        : switch preferences {
          | Nullable.Value(preferences)
            if !JsValue.isTruthy(error) && JsValue.isTruthy(preferences) =>
            React.jsx(\"ModerationScreenInner", {preferences: preferences})
          | _ =>
            let error = switch error->Nullable.toOption->Option.map(UI.errorToString) {
            | Some(message) if JsValue.isTruthy(message) => message
            | _ => l(Lingui.msgTag`Something went wrong, please try again.`)
            }
            <ErrorState error />
          }}
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})

let make = \"ModerationScreen"
