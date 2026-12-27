type response = {
  lowerBound: Null.t<float>,
  upperBound: Null.t<float>,
  ageRangeDeclaration?: Null.t<[#selfDeclared | #guardianDeclared | #confirmed]>,
  activeParentalControls?: array<string>,
  installId?: Null.t<string>,
  ageRangeSource?: Null.t<[#TIER_A | #TIER_B | #TIER_C | #TIER_D]>,
  significantChangeStatus?: Null.t<[#APPROVED | #PENDING | #DECLINED]>,
  significantChangeApprovalDate?: Null.t<float>,
  mostRecentApprovalDate?: Null.t<float>,
}

@get external lowerBound: response => Nullable.t<float> = "lowerBound"

type thresholds = {threshold1: float, threshold2: float, threshold3: float}

@module("expo-age-range")
external requestAgeRange: thresholds => promise<response> = "requestAgeRangeAsync"
