@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isE2E: bool = "IS_E2E"
@get external followingV2Enable: PostUi.features => string = "FollowingV2Enable"

// E2E does not evaluate the remote flag (or log an exposure).
let isFollowingV2Enabled = ax =>
  isE2E || ax->PostUi.features->PostUi.enabled(ax->PostUi.features->followingV2Enable)

// Native behavior is gated before consulting the remote flag. Future checks
// can add exact feed classification, backend capability and runtime support.
let isFollowingV2Eligible = ax => isNative && isFollowingV2Enabled(ax)

// The Home dot and separate Home fork also run on web, without enabling
// native-only freshness, positioning or persistence behavior there.
let isFollowingV2HomeDotEnabled = ax => isFollowingV2Enabled(ax)
let isFollowingV2HomeForkEnabled = ax => isFollowingV2Enabled(ax)
