type props = {route: {params: {posts: string}}}

@react.componentWithProps
let make = ({route: {params: {posts}}}: props) => {
  let uris = decodeURIComponent(posts)
  let {translate} = Lingui.useLingui()
  <LayoutHeaderUi.Screen testID="NotificationsActivityListScreen">
    <LayoutHeaderUi.Outer>
      <LayoutHeaderUi.BackButton />
      <LayoutHeaderUi.Content>
        <LayoutHeaderUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Notifications"}))}
        </LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <LayoutHeaderUi.Slot />
    </LayoutHeaderUi.Outer>
    <LegacyPostFeed
      feed={"posts|" ++ uris}
      disablePoll=true
      renderEmptyState={() =>
        <EmptyState
          icon={EmptyState.componentProp(SvgIconEditBig.\"EditBig_Stroke1_Corner0_Rounded")}
          iconSize=#"2xl"
          message={translate(Lingui.msgTag`No posts here`)}
        />}
      renderEndOfFeed={() => <Lists.Footer />}
    />
  </LayoutHeaderUi.Screen>
}

let \"NotificationsActivityListScreen" = make
