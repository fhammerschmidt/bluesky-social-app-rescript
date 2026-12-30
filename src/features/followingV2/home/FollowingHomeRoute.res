// Following v2 changes land in the gated fork on every platform.
@react.componentWithProps
let make = (props: HomeScreenUi.props) => {
  let analytics = PostUi.useAnalytics()
  if Eligibility.isFollowingV2HomeForkEnabled(analytics) {
    <FollowingV2Home {...props} />
  } else {
    <Home {...props} />
  }
}

let \"HomeScreen" = make
