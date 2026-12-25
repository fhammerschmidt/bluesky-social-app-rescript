module Style = NativeStyle
module Lingui = Bindings.Lingui

type props = {
  info: FeedSourceInfo.t,
  likeUri: string,
  setLikeUri: string => unit,
  likeCount: float,
  isPinned: bool,
  isTrending: bool,
  onTogglePinned: unit => unit,
  isFeedStateChangePending: bool,
  onOpenShareSheet: option<unit => unit>,
}

let \"DialogInner" = React.component((
  {
    info,
    likeUri,
    setLikeUri,
    likeCount,
    isPinned,
    isTrending,
    onTogglePinned,
    isFeedStateChangePending,
    onOpenShareSheet,
  }: props,
) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {hasSession} = StarterPackHeaderUi.useSession()
  let haptics = ProfileHeaderActionsUi.useHaptics()
  let control = AfterReportUi.useDialogContext()
  let reportDialogControl = ProfileLinkDialogUi.useReportDialogControl()
  let {mutateAsync: likeFeed, isPending: isLikePending} = ProfileHeaderLabelerUi.useLikeMutation()
  let {
    mutateAsync: unlikeFeed,
    isPending: isUnlikePending,
  } = ProfileHeaderLabelerUi.useUnlikeMutation()
  let isLiked = JsValue.isTruthy(likeUri)
  let uri = FeedSourceInfo.uri(info)
  let feedRkey = React.useMemo1(
    () => RescriptAtproto.AtUri.make(uri)->RescriptAtproto.AtUri.rkey,
    [uri],
  )
  let metric = event =>
    ax->PostUi.metric(event, dict{"feedUrl": JsValue.toUnknown(FeedSourceInfo.uri(info))})
  let onLikeError = reason => {
    ProfileListMenuUi.showErrorToast(
      l(
        Lingui.msgTag`There was an issue contacting the server, please check your internet connection and try again.`,
      ),
      {kind: #error},
    )
    ProfileListMenuUi.logError("Failed to toggle like", {message: JsValue.toUnknown(reason)})
  }
  let onToggleLiked = () => {
    if isLiked && JsValue.isTruthy(likeUri) {
      NativeControl.createAwaitFinallyGuardWithSuccess(
        () => (),
        () => {
          haptics.tap()
          unlikeFeed({uri: likeUri})
        },
        onLikeError,
        () => (),
        _ => {
          setLikeUri("")
          metric("feed:unlike")
        },
      )()->ignore
    } else {
      NativeControl.createAwaitFinallyGuardWithSuccess(
        () => (),
        () => {
          haptics.tap()
          likeFeed({uri: FeedSourceInfo.uri(info), cid: CustomFeedDialogUi.cid(info)})
        },
        onLikeError,
        () => (),
        res => {
          setLikeUri(res.uri)
          metric("feed:like")
        },
      )()->ignore
    }
  }
  let onPressShare = React.useCallback5(() => {
    haptics.tap()
    metric("feed:share")
    switch onOpenShareSheet {
    | Some(openShareSheet) if JsValue.isTruthy(openShareSheet) =>
      BadgeUi.closeThen(control, openShareSheet)
    | _ => InviteLinkUi.shareUrl(UrlHelpers.toShareUrl(CustomFeedDialogUi.route(info).href))->ignore
    }
  }, (ax, info, haptics, control, onOpenShareSheet))
  let onPressReport = React.useCallback1(
    () => BadgeUi.openDialog(reportDialogControl),
    [reportDialogControl],
  )
  <NativeView style={Style.Array([RescriptUi.gapMd])}>
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapMd])}>
      <CustomFeedDialogUi.UserAvatar kind=#algo size=48. avatar={FeedSourceInfo.avatar(info)} />
      <NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
        <RescriptUi.Text
          style={Style.Array([RescriptUi.text2xl, RescriptUi.fontBold, RescriptUi.leadingTight])}
          numberOfLines=2.
          emoji=true
        >
          {React.string(FeedSourceInfo.displayName(info))}
        </RescriptUi.Text>
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textSm,
            CustomFeedDialogUi.leadingRelaxed,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
          numberOfLines=1.
        >
          {Lingui.transWithComponents(
            Lingui.msg({
              message: Lingui.macroTemplate`By <0>${Lingui.Text(
                FeedSourceInfo.creatorHandle(info) == CustomFeedUi.trendingHandle
                  ? l(Lingui.msgTag`Bluesky`)
                  : Handles.sanitizeHandle(FeedSourceInfo.creatorHandle(info), Some("@"), None),
              )}</0>`,
            }),
            dict{
              "0": React.jsx(
                RescriptUi.InlineLinkText.make,
                {
                  style: Style.Array([
                    RescriptUi.textSm,
                    RescriptUi.underline,
                    Style.Object(t.atoms.text_contrast_medium),
                  ]),
                  numberOfLines: 1.,
                  label: l(
                    Lingui.msgTag`View ${Lingui.Text(
                      FeedSourceInfo.creatorHandle(info),
                    )}'s profile`,
                  ),
                  to: AvatarPreviewUi.makeProfileLink({
                    did: FeedSourceInfo.creatorDid(info),
                    handle: FeedSourceInfo.creatorHandle(info),
                  }),
                  onPress: _ => BadgeUi.close(control),
                  children: React.null,
                },
              ),
            },
          )}
        </RescriptUi.Text>
      </NativeView>
      <CustomFeedDialogUi.Button
        label={l(Lingui.msgTag`Share this feed`)}
        size=#small
        variant=#ghost
        color=#secondary
        shape=#round
        onPress=onPressShare
      >
        <CustomFeedDialogUi.ButtonIcon
          icon=SvgIconArrowOutOfBox.\"ArrowOutOfBoxModified_Stroke2_Corner2_Rounded" size=#lg
        />
      </CustomFeedDialogUi.Button>
    </NativeView>
    <ProfileListMenuUi.RichText
      value={CustomFeedDialogUi.description(info)} style={Style.Array([RescriptUi.textMd])}
    />
    {typeof(likeCount) == #number && likeCount > 0.
      ? <NativeView
          style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm, RescriptUi.alignCenter])}
        >
          <RescriptUi.InlineLinkText
            label={l(Lingui.msgTag`View users who like this feed`)}
            to={CustomFeedDialogUi.makeLikedByLink(
              FeedSourceInfo.creatorDid(info),
              feedRkey,
              #"liked-by",
            )}
            style={Style.Array([RescriptUi.underline, Style.Object(t.atoms.text_contrast_medium)])}
            onPress={_ => BadgeUi.close(control)}
          >
            {Lingui.trans(
              Lingui.msgTag`Liked by ${Lingui.Text(
                Lingui.pluralText(likeCount, {one: "# user", other: "# users"}),
              )}`,
            )}
          </RescriptUi.InlineLinkText>
        </NativeView>
      : React.null}
    {hasSession
      ? <>
          {!isTrending
            ? <NativeView
                style={Style.Array([
                  RescriptUi.flexRow,
                  RescriptUi.gapSm,
                  RescriptUi.alignCenter,
                  RescriptUi.ptSm,
                ])}
              >
                <CustomFeedDialogUi.Button
                  disabled={isLikePending || isUnlikePending}
                  label={l(Lingui.msgTag`Like this feed`)}
                  size=#small
                  color=#secondary
                  onPress=onToggleLiked
                  style={Style.Array([RescriptUi.flex1])}
                >
                  {isLiked
                    ? React.jsx(
                        SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
                        dict{
                          "size": JsValue.toUnknown("sm"),
                          "fill": JsValue.toUnknown(AvatarReadOnlyUi.pink(t.palette)),
                        },
                      )
                    : <CustomFeedDialogUi.ButtonIcon
                        icon=SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded"
                      />}
                  <BadgeUi.ButtonText>
                    {isLiked
                      ? Lingui.trans(Lingui.msgTag`Unlike`)
                      : Lingui.trans(Lingui.msgTag`Like`)}
                  </BadgeUi.ButtonText>
                </CustomFeedDialogUi.Button>
                <CustomFeedDialogUi.Button
                  disabled=isFeedStateChangePending
                  label={isPinned ? l(Lingui.msgTag`Unpin feed`) : l(Lingui.msgTag`Pin feed`)}
                  size=#small
                  color={isPinned ? #secondary : #primary}
                  onPress=onTogglePinned
                  style={Style.Array([RescriptUi.flex1])}
                >
                  <BadgeUi.ButtonText>
                    {isPinned
                      ? Lingui.trans(Lingui.msgTag`Unpin feed`)
                      : Lingui.trans(Lingui.msgTag`Pin feed`)}
                  </BadgeUi.ButtonText>
                  <CustomFeedDialogUi.ButtonIcon
                    icon=SvgIconPin.\"Pin_Stroke2_Corner0_Rounded" position=#right
                  />
                </CustomFeedDialogUi.Button>
              </NativeView>
            : React.null}
          <NativeView style={Style.Array([RescriptUi.ptXs, RescriptUi.gapLg])}>
            <ProfileSectionUi.Divider />
            <NativeView
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.gapSm,
                RescriptUi.justifyBetween,
              ])}
            >
              <RescriptUi.Text
                style={Style.Array([RescriptUi.italic, Style.Object(t.atoms.text_contrast_medium)])}
              >
                {Lingui.trans(Lingui.msgTag`Something wrong? Let us know.`)}
              </RescriptUi.Text>
              <CustomFeedDialogUi.Button
                label={l(Lingui.msgTag`Report feed`)}
                size=#small
                variant=#solid
                color=#secondary
                onPress=onPressReport
              >
                <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Report feed`)}</BadgeUi.ButtonText>
                <CustomFeedDialogUi.ButtonIcon
                  icon=SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded" position=#right
                />
              </CustomFeedDialogUi.Button>
            </NativeView>
            {switch CustomFeedDialogUi.view(info) {
            | Nullable.Value(view) if JsValue.isTruthy(view) =>
              <ProfileListMenuUi.ReportDialog
                control=reportDialogControl
                showSuccessToast=true
                subject={CustomFeedDialogUi.FeedReportSubject.make(view)}
              />
            | view => ReactElements.FalsyChild.make(JsValue.toUnknown(view))
            }}
          </NativeView>
        </>
      : React.null}
  </NativeView>
})

let make = \"DialogInner"
