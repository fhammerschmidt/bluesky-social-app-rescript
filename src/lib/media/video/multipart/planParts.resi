type partPlan = {
  partNumber: float,
  offset: float,
  size: float,
}

let planParts: (float, float) => array<partPlan>
let getMissingParts: (array<partPlan>, array<float>) => array<partPlan>
