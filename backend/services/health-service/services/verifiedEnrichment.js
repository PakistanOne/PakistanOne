function missing(value) {
  return value == null || (typeof value === 'string' && !value.trim()) || (Array.isArray(value) && value.length === 0);
}
function missingFieldPatch(current, verified) {
  const allowed = ['address','website','phones','emails','description','openingHours','departments','services','imageUrl','imageSourceUrl'];
  const patch = {};
  for (const field of allowed) if (missing(current[field]) && !missing(verified[field])) patch[field] = verified[field];
  // Coordinates are an atomic pair; never mix values from separate sources.
  if ((missing(current.latitude) || missing(current.longitude)) && Number.isFinite(verified.latitude) && Number.isFinite(verified.longitude) && verified.locationSourceUrl) {
    patch.latitude = verified.latitude; patch.longitude = verified.longitude; patch.locationSourceUrl = verified.locationSourceUrl;
  }
  if (Object.keys(patch).length) patch.sourceUrls = [...new Set([...(current.sourceUrls || []), ...(verified.sourceUrls || [])])];
  return patch;
}
module.exports = { missingFieldPatch };
