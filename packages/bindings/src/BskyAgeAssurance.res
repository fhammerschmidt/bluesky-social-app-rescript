type filters = {countryCode: string, regionCode: Nullable.t<string>, platform: string}

type metadata = {
  accountCreatedAt: Nullable.t<string>,
  declaredAge: Nullable.t<float>,
  assuredAge?: float,
}

type result = {access: string, reason: string}

@module("@bsky/sdk/utils")
external getRegionConfig: (
  RescriptAtproto.AgeAssurance.config,
  filters,
) => Nullable.t<RescriptAtproto.AgeAssurance.region> = "getAgeAssuranceRegionConfig"

@module("@bsky/sdk/utils")
external computeRegionAccess: (
  RescriptAtproto.AgeAssurance.region,
  metadata,
) => Nullable.t<result> = "computeAgeAssuranceRegionAccess"

@get external access: result => Nullable.t<string> = "access"
