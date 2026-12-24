let useFollowersPromoDismissed = () => {
  let (dismissed, setDismissed) = InviteFriendsUi.usePromoStorage(
    InviteFriendsUi.device,
    ["inviteFriendsFollowersPromoDismissed"],
  )
  (dismissed->Option.getOr(false), setDismissed)
}
