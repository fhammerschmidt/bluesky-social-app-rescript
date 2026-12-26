let useComputeAgeAssuranceRegionAccess = () => {
  let context = AgeAssuranceServerDataUi.useContext()
  let config = context.config->Nullable.fromOption
  let metadata = context.metadata->Nullable.fromOption
  React.useCallback3(geolocation =>
    if !JsValue.isTruthy(config) {
      AgeAssuranceLogger.warn(
        AgeAssuranceLogger.logger,
        "useComputeAgeAssuranceRegionAccess: missing config",
      )->ignore
      AgeAssuranceTypes.\"AgeAssuranceAccess".unknown
    } else {
      let region = AgeAssuranceUtil.getAgeAssuranceRegionConfigWithFallback(
        Nullable.getUnsafe(config),
        geolocation,
      )
      let result = BskyAgeAssurance.computeRegionAccess(
        region,
        {
          accountCreatedAt: AgeAssuranceUtil.accountCreatedAt(metadata),
          declaredAge: AgeAssuranceUtil.declaredAge(metadata),
        },
      )
      if JsValue.isTruthy(result) {
        AgeAssuranceTypes.parseAccessFromString(Nullable.getUnsafe(result).access)
      } else {
        AgeAssuranceTypes.\"AgeAssuranceAccess".full
      }
    }
  , (config, AgeAssuranceUtil.accountCreatedAt(metadata), AgeAssuranceUtil.declaredAge(metadata)))
}
