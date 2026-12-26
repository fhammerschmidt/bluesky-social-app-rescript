import {type AgeAssuranceAccess} from '#/ageAssurance/ageAssuranceTypes'
import {type Geolocation} from '#/geolocation'

export function useComputeAgeAssuranceRegionAccess(): (
  geolocation: Geolocation,
) => AgeAssuranceAccess
