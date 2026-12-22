@react.component
let make: (
  ~view: PublicationUtils.publication,
  ~size: float,
  ~author: Nullable.t<Bindings.ProfileModeration.view>,
) => React.element

let publicationIcon: React.component<
  props<PublicationUtils.publication, float, Nullable.t<Bindings.ProfileModeration.view>>,
>
