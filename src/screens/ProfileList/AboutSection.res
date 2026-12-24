module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  ref?: React.ref<Null.t<ProfileSectionUi.sectionRef>>,
  list: RescriptAtproto.Graph.listView,
  onPressAddUser: unit => unit,
  headerHeight: float,
  scrollElRef: ProfileSectionUi.listRef,
}

let \"AboutSection" = React.component((
  {?ref, list, onPressAddUser, headerHeight, scrollElRef}: props,
) => {
  let l = Lingui.useLingui().translate
  let {currentAccount} = StarterPackCardUi.useSession()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let (isScrolledDown, setIsScrolledDown) = Bindings.ReactState.useBoolState(false)
  let creatorDid = list->RescriptAtproto.Graph.listCreator->RescriptAtproto.Graph.creatorDid
  let isOwner = switch currentAccount {
  | Nullable.Value(account) => creatorDid == account.did
  | _ => false
  }
  let onScrollToTop = React.useCallback2(
    () => ProfileSectionUi.scrollToTop(scrollElRef, headerHeight),
    (scrollElRef, headerHeight),
  )
  Bindings.ReactState.useImperativeHandleEveryRender(ref, () => {
    ProfileSectionUi.scrollToTop: onScrollToTop,
  })
  let renderHeader = React.useCallback4(() =>
    if !isOwner {
      <Bindings.NativeView />
    } else {
      <Bindings.NativeView
        style={Style.Array(
          gtMobile
            ? [RescriptUi.pxLg, RescriptUi.pyMd, RescriptUi.flexRowReverse]
            : [RescriptUi.pxSm, RescriptUi.pySm],
        )}
      >
        <ProfileListSectionUi.Button
          testID="addUserBtn"
          label={l(Lingui.msgTag`Add a user to this list`)}
          onPress=onPressAddUser
          color=#primary
          size=#small
          variant={gtMobile ? #ghost : #outline}
          style={Style.Array([gtMobile ? RescriptUi.pySm : RescriptUi.pyMd])}
        >
          <ProfileEditFormUi.ButtonIcon icon=SvgIconPerson.\"PersonPlus_Stroke2_Corner0_Rounded" />
          <ProfileListSectionUi.ButtonText>
            {Lingui.trans(Lingui.msgTag`Add people`)}
          </ProfileListSectionUi.ButtonText>
        </ProfileListSectionUi.Button>
      </Bindings.NativeView>
    }
  , (isOwner, l, onPressAddUser, gtMobile))
  let renderEmptyState = React.useCallback3(() =>
    <Bindings.NativeView style={Style.Array([RescriptUi.gapXl, RescriptUi.alignCenter])}>
      <ProfileListSectionUi.EmptyState
        icon=SvgIconBulletList.\"BulletList_Stroke1_Corner0_Rounded"
        message={l(Lingui.msgTag`This list is empty.`)}
      />
      {isOwner
        ? <ProfileListSectionUi.Button
            testID="emptyStateAddUserBtn"
            label={l(Lingui.msgTag`Start adding people`)}
            onPress=onPressAddUser
            color=#primary
            size=#small
          >
            <ProfileEditFormUi.ButtonIcon
              icon=SvgIconPerson.\"PersonPlus_Stroke2_Corner0_Rounded"
            />
            <ProfileListSectionUi.ButtonText>
              {Lingui.trans(Lingui.msgTag`Start adding people!`)}
            </ProfileListSectionUi.ButtonText>
          </ProfileListSectionUi.Button>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
  , (l, isOwner, onPressAddUser))
  <Bindings.NativeView>
    <ProfileListSectionUi.ListMembers
      testID="listItems"
      list={list->RescriptAtproto.Graph.listUri}
      scrollElRef
      renderHeader
      renderEmptyState
      headerOffset=headerHeight
      onScrolledDownChange=setIsScrolledDown
    />
    {isScrolledDown
      ? <ProfileSectionUi.LoadLatestBtn
          onPress=onScrollToTop label={l(Lingui.msgTag`Scroll to top`)} showIndicator=false
        />
      : Bindings.ReactElements.falseNode}
  </Bindings.NativeView>
})

let make = \"AboutSection"
