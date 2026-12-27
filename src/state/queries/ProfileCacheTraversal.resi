let findPagedProfiles: (
  ReactQuery.client,
  string,
  string,
  'page => array<ProfileModeration.view>,
) => Iterable.t<ProfileModeration.view>
