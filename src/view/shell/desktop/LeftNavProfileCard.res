module Style = NativeStyle
module Ui = RescriptUi
module Navigation = ReactNavigation
module Profile = ProfileModeration

module SwitchMenuItemAvatar = {
  @react.component
  let make = (~profile: option<Profile.view>) => {
    let profile = LeftNavUi.nullableProfile(profile)
    let live = LiveNowState.useActorStatus(profile)->LiveStatusTypes.isActive
    <NativeView>
      <UserAvatar
        avatar=?{ReactElements.optionalNullProp(BottomBarUi.avatar(profile))}
        size=20.
        kind={BottomBarUi.avatarKind(BottomBarUi.isLabeler(profile))}
        live
        hideLiveBadge=true
      />
    </NativeView>
  }
}

let switchHandle = (account: SessionAccount.t, profile: option<Profile.view>) =>
  Handles.sanitizeHandle(profile->Option.mapOr(account.handle, Profile.handle), Some("@"), None)

module SwitchMenuItems = {
  @react.component
  let make = (
    ~accounts: array<LeftNavUi.otherAccount>,
    ~signOutPromptControl: DialogTypes.control,
  ) => {
    let {translate} = Lingui.useLingui()
    let {currentAccount} = SessionContexts.useSession()
    let {onPressSwitchAccount, pendingDid} = UseAccountSwitcher.useAccountSwitcher()
    let navigation = Navigation.useNavigation()
    let {control} = Menu.useMenuContext()
    let currentRoute = Navigation.useNavigationState(NavigationRoutes.getCurrentRoute)
    let profileLink = currentAccount->Option.mapOr("/", LeftNavUi.profileHref)
    let isCurrent = LeftNavUi.isCurrentProfile(currentRoute, currentAccount)
    let {setShowLoggedOut} = LoggedOutState.useLoggedOutViewControls()
    let closeEverything = SettingsRootUi.useCloseAllActiveElements()
    let onAddAnotherAccount = (_event: NativeEvents.gestureResponderEvent) => {
      setShowLoggedOut(true)
      closeEverything()
    }
    let onProfilePress = event => {
      if !(AppEnv.isWeb && LeftNavUi.modifiedClick(event)) {
        if AppEnv.isWeb {
          NativeEvents.preventGestureDefault(event)
        }
        let onNavigate = () => {
          if isCurrent {
            Events.emitSoftReset()
          } else {
            LeftNavUi.navigatePath(navigation, profileLink)
          }
        }
        if AppEnv.isIos {
          onNavigate()
        } else if AppEnv.isNative {
          DialogTypes.closeControl(control)
          onNavigate()
        } else {
          control.close(Some(onNavigate))
        }
      }
    }
    <Menu.OuterView>
      {if Array.length(accounts) > 0 {
        <>
          <Menu.LabelTextView>{Lingui.trans(Lingui.msgTag`Switch account`)}</Menu.LabelTextView>
          <Menu.GroupView>
            {accounts
            ->Array.map(({account, profile}) =>
              <Menu.ItemView
                key=account.did
                disabled={JsValue.isTruthy(pendingDid)}
                style={Style.Array([
                  Ui.gapSm,
                  Style.Object(dict{"minWidth": JsValue.toUnknown(150.)}),
                ])}
                label={translate(
                  Lingui.msg({
                    message: Lingui.macroTemplate`Switch to ${Lingui.Text(
                      switchHandle(account, profile),
                    )}`,
                  }),
                )}
                onPress={_ => onPressSwitchAccount(account, #SwitchAccount)->ignore}
              >
                <SwitchMenuItemAvatar profile />
                <Menu.ItemTextView>
                  {React.string(switchHandle(account, profile))}
                </Menu.ItemTextView>
              </Menu.ItemView>
            )
            ->React.array}
          </Menu.GroupView>
          <Menu.DividerView />
        </>
      } else {
        ReactElements.falseNode
      }}
      <Menu.GroupView>
        <Menu.ItemView
          label={translate(Lingui.msgTag`Go to profile`)} onPress=onProfilePress href=profileLink
        >
          <Menu.ItemIconView icon={SvgIconUserCircle.\"UserCircle_Stroke2_Corner0_Rounded"} />
          <Menu.ItemTextView>{Lingui.trans(Lingui.msgTag`Go to profile`)}</Menu.ItemTextView>
        </Menu.ItemView>
        <Menu.ItemView
          label={translate(Lingui.msgTag`Add another account`)} onPress=onAddAnotherAccount
        >
          <Menu.ItemIconView icon={SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"} />
          <Menu.ItemTextView>{Lingui.trans(Lingui.msgTag`Add another account`)}</Menu.ItemTextView>
        </Menu.ItemView>
        <Menu.ItemView
          label={translate(Lingui.msgTag`Sign out`)}
          onPress={event => signOutPromptControl.open_(DialogTypes.eventOptions(event))}
        >
          <Menu.ItemIconView icon={SvgIconArrow.\"ArrowBoxLeft_Stroke2_Corner0_Rounded"} />
          <Menu.ItemTextView>{Lingui.trans(Lingui.msgTag`Sign out`)}</Menu.ItemTextView>
        </Menu.ItemView>
      </Menu.GroupView>
    </Menu.OuterView>
  }
}

type cardState = Placeholder | Ready(Profile.view)

@react.component
let make = (~minimal) => {
  let {currentAccount, accounts} = SessionContexts.useSession()
  let {logoutEveryAccount} = SessionContexts.useSessionApi()
  let query = ProfileQueries.useProfilesQuery({
    handles: accounts->Array.map(account => account.PersistedSchema.did),
  })
  let profiles =
    query
    ->ReactQuery.fullNullableData
    ->Nullable.toOption
    ->Option.map(data => data.ProfileQueries.profiles)
  let signOutPromptControl = Dialog.useDialogControl()
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  let currentAccount = currentAccount->Option.getUnsafe
  let profile =
    profiles->Option.flatMap(profiles =>
      profiles->Array.find(profile => Profile.did(profile) === currentAccount.did)
    )
  let otherAccounts =
    accounts
    ->Array.filter(account => account.PersistedSchema.did !== currentAccount.did)
    ->Array.map(account => {
      LeftNavUi.account,
      profile: profiles->Option.flatMap(profiles =>
        profiles->Array.find(profile => Profile.did(profile) === account.did)
      ),
    })
  let live =
    LiveNowState.useActorStatus(LeftNavUi.nullableProfile(profile))->LiveStatusTypes.isActive
  let cardState = switch profile {
  | Some(profile) if !ReactQuery.fullLoadingObserved(query) => Ready(profile)
  | _ => Placeholder
  }
  <NativeView
    style={Style.Array([Ui.pbMd, !minimal ? Style.Array([Ui.wFull, Ui.alignStart]) : Style.False])}
  >
    {switch cardState {
    | Ready(profile) =>
      let renderTrigger = (props, label, state: MenuTypes.state, control: DialogTypes.control) => {
        let activeValue = state.hovered || state.focused ? Some(true) : control.isOpen
        let active = activeValue->Option.getOr(false)
        let style = Style.Array([
          Ui.wFull,
          Ui.transitionColor,
          active ? Style.Object(theme.atoms.bg_contrast_25) : Ui.transitionDelay50ms,
          Ui.roundedFull,
          Ui.justifyBetween,
          Ui.alignCenter,
          Ui.flexRow,
          Style.Object(dict{"gap": JsValue.toUnknown(6.)}),
          !minimal ? Style.Array([Ui.plLg, Ui.prMd]) : Style.False,
        ])
        let children =
          <>
            <NativeView
              style={Style.Array([
                !NativeSystemUi.getIsReducedMotionEnabled()
                  ? Style.Array([
                      Ui.transitionTransform,
                      Style.Object(dict{"transitionDuration": JsValue.toUnknown("250ms")}),
                      !active ? Ui.transitionDelay50ms : Style.False,
                    ])
                  : Style.False,
                Ui.relative,
                Ui.z10,
                switch activeValue {
                | Some(true) =>
                  Style.Object(
                    dict{
                      "transform": JsValue.toUnknown([
                        dict{"scale": JsValue.toUnknown(!minimal ? 2. / 3. : 0.8)},
                        dict{"translateX": JsValue.toUnknown(!minimal ? -22. : 0.)},
                      ]),
                    },
                  )
                | Some(false) => Style.False
                | None => Style.Undefined
                },
              ])}
            >
              <UserAvatar
                avatar=?{ReactElements.optionalNullProp(Profile.avatar(profile))}
                size=48.
                kind={BottomBarUi.avatarKind(BottomBarUi.isLabeler(Nullable.make(profile)))}
                live
              />
            </NativeView>
            {!minimal
              ? <>
                  <NativeView
                    style={Style.Array([
                      Ui.flex1,
                      Ui.transitionOpacity,
                      !active ? Ui.transitionDelay50ms : Style.False,
                      Style.Object(
                        dict{
                          "marginLeft": JsValue.toUnknown(-Ui.spaceXl),
                          "opacity": JsValue.toUnknown(active ? 1. : 0.),
                        },
                      ),
                    ])}
                  >
                    <Typography
                      emoji=true
                      style={Style.Array([Ui.fontBold, Ui.textSm, Ui.leadingSnug])}
                      numberOfLines=1.
                    >
                      {React.string(
                        DisplayNames.sanitizeDisplayName(
                          Profile.displayName(profile)
                          ->Option.filter(name => name !== "")
                          ->Option.getOr(Profile.handle(profile)),
                          Nullable.undefined,
                        ),
                      )}
                    </Typography>
                    <Typography
                      style={Style.Array([
                        Ui.textXs,
                        Ui.leadingSnug,
                        Style.Object(theme.atoms.text_contrast_medium),
                      ])}
                      numberOfLines=1.
                    >
                      {React.string(
                        Handles.sanitizeHandle(Profile.handle(profile), Some("@"), None),
                      )}
                    </Typography>
                  </NativeView>
                  {React.jsx(
                    SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded",
                    dict{
                      "aria-hidden": JsValue.toUnknown(true),
                      "style": JsValue.toUnknown([
                        Style.Object(theme.atoms.text_contrast_medium),
                        Ui.transitionOpacity,
                        Style.Object(dict{"opacity": JsValue.toUnknown(active ? 1. : 0.)}),
                      ]),
                      "size": JsValue.toUnknown("sm"),
                    },
                  )}
                </>
              : ReactElements.falseNode}
          </>
        React.jsx(
          Button.make,
          LeftNavUi.buttonTriggerProps({label: label}, props, {style, children}),
        )
      }
      <Menu.RootView>
        <Menu.TriggerView label={translate(Lingui.msgTag`Switch accounts`)}>
          {child =>
            switch child {
            | MenuTypes.Native({props, state, control}) =>
              renderTrigger(props, props.accessibilityLabel, state, control)
            | Web({props, state, control}) =>
              renderTrigger(props, props.accessibilityLabel, state, control)
            }}
        </Menu.TriggerView>
        <SwitchMenuItems accounts=otherAccounts signOutPromptControl />
      </Menu.RootView>
    | Placeholder =>
      <LoadingPlaceholder
        width={LoadingPlaceholder.Number(48.)}
        height={LoadingPlaceholder.Number(48.)}
        style={Style.Array([Ui.roundedFull, !minimal ? Ui.mlLg : Style.False])}
      />
    }}
    <SettingsRootUi.PromptBasic
      control=signOutPromptControl
      title={translate(Lingui.msgTag`Sign out?`)}
      description={translate(Lingui.msgTag`You will be signed out of all your accounts.`)}
      onConfirm={() => logoutEveryAccount(#Settings)}
      confirmButtonCta={translate(Lingui.msgTag`Sign out`)}
      cancelButtonCta={translate(Lingui.msgTag`Cancel`)}
      confirmButtonColor=#negative
    />
  </NativeView>
}
