@react.component
let make: (
  ~view: PublicationUtils.publication,
  ~size: float,
  ~author: Nullable.t<ProfileModeration.view>,
) => React.element

let \"PublicationIcon": React.component<
  props<PublicationUtils.publication, float, Nullable.t<ProfileModeration.view>>,
>
