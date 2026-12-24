module Profile = Bindings.ProfileModeration

type likeProps = {uri: string, cid: string}
type unlikeProps = {uri: string}
type likeResult = {uri: string}
type likeMutation = {mutateAsync: likeProps => promise<likeResult>, isPending: bool}
type unlikeMutation = {mutateAsync: unlikeProps => promise<unit>, isPending: bool}
@module("#/state/queries/like") external useLikeMutation: unit => likeMutation = "useLikeMutation"

@module("#/state/queries/like")
external useUnlikeMutation: unit => unlikeMutation = "useUnlikeMutation"

type toggleLiked = (
  PostUi.analytics,
  Profile.labeler,
  ProfileHeaderActionsUi.haptics,
  string,
  unlikeProps => promise<unit>,
  likeProps => promise<likeResult>,
  (float => float) => unit,
  string => unit,
  Bindings.Lingui.descriptor => string,
) => promise<unit>

module LikedByLink = {
  type params = {name: string}
  type destination = {screen: [#ProfileLabelerLikedBy], params: params}

  type props = {
    to: destination,
    size: [#tiny],
    label: string,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}
