import {type AgeAssuranceAccess} from '#/ageAssurance/ageAssuranceTypes'
import {type Geolocation} from '#/geolocation/geolocationProvider'

export function useComputeAgeAssuranceRegionAccess(): (
  geolocation: Geolocation,
) => AgeAssuranceAccess
