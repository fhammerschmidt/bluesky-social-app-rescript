type input = {
  common: PostFeedRows.input,
  isAnchored: bool,
  isRetryingError: bool,
  refreshError: Nullable.t<JsError.t>,
}

let plan: input => array<PostFeedRows.row>
