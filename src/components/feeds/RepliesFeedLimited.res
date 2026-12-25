module Lingui = Bindings.Lingui

module EmptyState = {
  type props = {testID: string, icon: TEMPLATE.icon, message: string}
  @module("#/view/com/util/EmptyState") external make: React.component<props> = "EmptyState"
}

type props = {hasPosts?: bool}

let \"RepliesFeedLimited" = React.component(({?hasPosts}: props) => {
  let {translate} = Lingui.useLingui()
  <EmptyState
    testID="repliesPageFillLimit"
    icon=SvgIconMessage.\"Message_Stroke1_Corner0_Rounded_Filled"
    message={hasPosts->Option.getOr(false)
      ? translate(
          Lingui.msg({
            message: "No more posts or replies found in recent activity. Older posts are unavailable at this time.",
            comment: "Shown only in the rare case where we cannot fully populate the replies feed for a user. \"Activity\" means posts, replies, reposts, etc. This variant appears after some posts or replies have been shown.",
          }),
        )
      : translate(
          Lingui.msg({
            message: "No posts or replies found in recent activity. Older posts are unavailable at this time.",
            comment: "Shown only in the rare case where we cannot fully populate the replies feed for a user. \"Activity\" means posts, replies, reposts, etc. This variant appears when no posts or replies could be shown.",
          }),
        )}
  />
})

let make = \"RepliesFeedLimited"
