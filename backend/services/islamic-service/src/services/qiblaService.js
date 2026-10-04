// Kaaba coordinates used for Qibla bearing calculation.
// Latitude: 21.4225° N
// Longitude: 39.8262° E
const KAABA_LATITUDE = 21.4225;
const KAABA_LONGITUDE = 39.8262;

function toRadians(degrees) {
  return (degrees * Math.PI) / 180;
}

function toDegrees(radians) {
  return (radians * 180) / Math.PI;
}

/**
 * Calculate the initial great-circle bearing
 * from a user's location toward the Kaaba.
 *
 * Result:
 * 0   = North
 * 90  = East
 * 180 = South
 * 270 = West
 */
function calculateQiblaDirection(latitude, longitude) {
  const userLat = toRadians(latitude);
  const userLng = toRadians(longitude);

  const kaabaLat = toRadians(KAABA_LATITUDE);
  const kaabaLng = toRadians(KAABA_LONGITUDE);

  const longitudeDifference = kaabaLng - userLng;

  const y =
    Math.sin(longitudeDifference) *
    Math.cos(kaabaLat);

  const x =
    Math.cos(userLat) * Math.sin(kaabaLat) -
    Math.sin(userLat) *
      Math.cos(kaabaLat) *
      Math.cos(longitudeDifference);

  let bearing = toDegrees(Math.atan2(y, x));

  // Normalize to 0–360 degrees.
  bearing = (bearing + 360) % 360;

  return Number(bearing.toFixed(2));
}

module.exports = {
  calculateQiblaDirection,
  KAABA_LATITUDE,
  KAABA_LONGITUDE,
};