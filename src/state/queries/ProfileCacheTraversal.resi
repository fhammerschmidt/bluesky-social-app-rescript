let findPagedProfilesBy: (
  ReactQuery.client,
  string,
  string,
  'page => array<'item>,
  'item => ProfileModeration.view,
) => Iterable.t<ProfileModeration.view>

let findPagedProfiles: (
  ReactQuery.client,
  string,
  string,
  'page => array<ProfileModeration.view>,
) => Iterable.t<ProfileModeration.view>
