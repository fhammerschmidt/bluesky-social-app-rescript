module Style = NativeStyle

let icon = (component: TEMPLATE.icon, size, style) =>
  React.jsx(component, dict{"size": JsValue.toUnknown(size), "style": JsValue.toUnknown(style)})

module AccountItem = {
  type props = {
    profile?: ProfileModeration.view,
    account: SessionAccount.t,
    onSelect: SessionAccount.t => unit,
    isCurrentAccount: bool,
    isPendingAccount: bool,
  }

  @react.componentWithProps
  let make = ({?profile, account, onSelect, isCurrentAccount, isPendingAccount}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let liveStatus = LiveNowState.useActorStatus(
      switch profile {
      | Some(profile) => Nullable.make(profile)
      | None => Nullable.undefined
      },
    )
    let onPress = React.useCallback2(() => onSelect(account), (account, onSelect))
    let isLoggedOut = switch account.refreshJwt {
    | Some(token) if token != "" => AccountListUi.isJwtExpired(token)
    | _ => true
    }
    let avatar = switch profile {
    | Some(profile) => ReactElements.optionalNullProp(ProfileModeration.avatar(profile))
    | None => None
    }
    let kind = switch profile->Option.flatMap(ProfileModeration.associated) {
    | Some(associated) if JsValue.isTruthy(associated.labeler) => #labeler
    | _ => #user
    }
    let displayName = switch profile {
    | Some(profile) =>
      switch ProfileModeration.displayName(profile) {
      | Some(name) if name != "" => name
      | _ =>
        let handle = ProfileModeration.handle(profile)
        handle == "" ? account.handle : handle
      }
    | None => account.handle
    }
    <AccountListUi.RenderButton
      testID={`chooseAccountBtn-${account.handle}`}
      key=account.did
      style={Style.Array([RescriptUi.wFull])}
      onPress
      label={isCurrentAccount
        ? l(Lingui.msgTag`Continue as ${Lingui.Text(account.handle)} (currently signed in)`)
        : l(Lingui.msgTag`Sign in as ${Lingui.Text(account.handle)}`)}
    >
      {({hovered, pressed}) =>
        <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.pLg,
            RescriptUi.gapSm,
            hovered || pressed || isPendingAccount
              ? Style.Object(theme.atoms.bg_contrast_25)
              : Style.False,
          ])}
        >
          <UserAvatar
            ?avatar size=48. kind live={LiveStatusTypes.isActive(liveStatus)} hideLiveBadge=true
          />
          <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs, RescriptUi.pr2xl])}>
            <NativeView
              style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
            >
              <RescriptUi.Text
                emoji=true
                style={Style.Array([
                  RescriptUi.fontMedium,
                  RescriptUi.leadingTight,
                  RescriptUi.textMd,
                ])}
                numberOfLines=1.
              >
                {React.string(DisplayNames.sanitizeDisplayName(displayName, Nullable.undefined))}
              </RescriptUi.Text>
              {switch profile {
              | Some(profile) => <ProfileBadges profile size=#sm />
              | None => React.null
              }}
            </NativeView>
            <RescriptUi.Text
              style={Style.Array([
                RescriptUi.leadingTight,
                Style.Object(theme.atoms.text_contrast_medium),
                RescriptUi.textSm,
              ])}
            >
              {React.string(Handles.sanitizeHandle(account.handle, Some("@"), None))}
            </RescriptUi.Text>
            {isLoggedOut
              ? <RescriptUi.Text
                  style={Style.Array([
                    RescriptUi.leadingTight,
                    RescriptUi.textXs,
                    RescriptUi.italic,
                    Style.Object(theme.atoms.text_contrast_medium),
                  ])}
                >
                  {Lingui.trans(Lingui.msgTag`Logged out`)}
                </RescriptUi.Text>
              : React.null}
          </NativeView>
          {isCurrentAccount
            ? <NativeView
                style={Style.Array([
                  Style.Object(
                    dict{
                      "width": JsValue.toUnknown(20.),
                      "height": JsValue.toUnknown(20.),
                      "backgroundColor": JsValue.toUnknown(RescriptUi.positive500(theme.palette)),
                    },
                  ),
                  RescriptUi.roundedFull,
                  RescriptUi.justifyCenter,
                  RescriptUi.alignCenter,
                ])}
              >
                {icon(
                  SvgIconCheck.\"CheckThick_Stroke2_Corner0_Rounded",
                  #xs,
                  Style.Array([
                    Style.Object(dict{"color": JsValue.toUnknown(RescriptUi.white(theme.palette))}),
                  ]),
                )}
              </NativeView>
            : icon(
                SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
                #md,
                Style.Array([Style.Object(theme.atoms->RescriptUi.textContrastLow)]),
              )}
        </NativeView>}
    </AccountListUi.RenderButton>
  }
}

type props = {
  onSelectAccount: SessionAccount.t => unit,
  onSelectOther: unit => unit,
  otherLabel?: string,
  pendingDid: Null.t<string>,
}

@react.componentWithProps
let make = ({onSelectAccount, onSelectOther, ?otherLabel, pendingDid}: props) => {
  let {currentAccount, accounts} = SessionAccount.useSession()
  let theme = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let profiles = AccountListUi.useProfilesQuery({
    handles: accounts->Array.map(account => account.SessionAccount.did),
  })->ReactQuery.fullData
  let onPressAddAccount = React.useCallback1(() => onSelectOther(), [onSelectOther])
  let pending = JsValue.isTruthy(pendingDid)
  <NativeView
    pointerEvents={pending ? #none : #auto}
    style={Style.Array([
      RescriptUi.roundedLg,
      RescriptUi.overflowHidden,
      RescriptUi.border,
      Style.Object(theme.atoms.border_contrast_low),
    ])}
  >
    {accounts
    ->Array.map(account =>
      <React.Fragment key=account.did>
        <AccountItem
          profile=?{profiles->Option.flatMap(profiles =>
            JsArray.findRaw(
              profiles.AccountListUi.profiles,
              profile => ProfileModeration.did(profile) == account.did,
            )->Nullable.toOption
          )}
          account
          onSelect=onSelectAccount
          isCurrentAccount={Some(account.did) ===
            currentAccount->Option.map(account => account.SessionAccount.did)}
          isPendingAccount={Null.Value(account.did) === pendingDid}
        />
        <NativeView
          style={Style.Array([RescriptUi.borderB, Style.Object(theme.atoms.border_contrast_low)])}
        />
      </React.Fragment>
    )
    ->React.array}
    <AccountListUi.RenderButton
      testID="chooseAddAccountBtn"
      style={Style.Array([RescriptUi.flex1])}
      onPress=?{pending ? None : Some(onPressAddAccount)}
      label={l(Lingui.msgTag`Sign in to account that is not listed`)}
    >
      {({hovered, pressed}) =>
        <NativeView
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.pLg,
            RescriptUi.gapSm,
            hovered || pressed ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
          ])}
        >
          <NativeView
            style={Style.Array([
              Style.Object(theme.atoms.bg_contrast_25),
              RescriptUi.roundedFull,
              Style.Object(dict{"width": JsValue.toUnknown(48.), "height": JsValue.toUnknown(48.)}),
              RescriptUi.justifyCenter,
              RescriptUi.alignCenter,
              hovered || pressed ? Style.Object(theme.atoms->RescriptUi.bgContrast50) : Style.False,
            ])}
          >
            {icon(
              SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded",
              #md,
              Style.Array([Style.Object(theme.atoms->RescriptUi.textContrastLow)]),
            )}
          </NativeView>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.flex1,
              RescriptUi.leadingTight,
              RescriptUi.textMd,
              RescriptUi.fontMedium,
            ])}
          >
            {switch otherLabel {
            | Some(label) => React.string(label)
            | None => Lingui.trans(Lingui.msgTag`Other account`)
            }}
          </RescriptUi.Text>
          {icon(
            SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
            #md,
            Style.Array([Style.Object(theme.atoms->RescriptUi.textContrastLow)]),
          )}
        </NativeView>}
    </AccountListUi.RenderButton>
  </NativeView>
}

let \"AccountList" = make
