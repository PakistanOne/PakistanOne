// Kaaba coordinates used for Qibla bearing calculation.
// Latitude: 21.4225° N
// Longitude: 39.8262° E
const KAABA_LATITUDE = 21.4225;

const KAABA_LONGITUDE = 39.8262;

class QiblaService {
  constructor({
    KAABA_LATITUDE: providedKAABA_LATITUDE = KAABA_LATITUDE,
    KAABA_LONGITUDE: providedKAABA_LONGITUDE = KAABA_LONGITUDE,
  } = {}) {
    this.KAABA_LATITUDE = providedKAABA_LATITUDE;
    this.KAABA_LONGITUDE = providedKAABA_LONGITUDE;
  }

  toRadians(degrees) {
    return (degrees * Math.PI) / 180;
  }

  toDegrees(radians) {
    return (radians * 180) / Math.PI;
  }

  calculateQiblaDirection(latitude, longitude) {
    const userLat = this.toRadians(latitude);
    const userLng = this.toRadians(longitude);

    const kaabaLat = this.toRadians(this.KAABA_LATITUDE);
    const kaabaLng = this.toRadians(this.KAABA_LONGITUDE);

    const longitudeDifference = kaabaLng - userLng;

    const y =
      Math.sin(longitudeDifference) *
      Math.cos(kaabaLat);

    const x =
      Math.cos(userLat) * Math.sin(kaabaLat) -
      Math.sin(userLat) *
        Math.cos(kaabaLat) *
        Math.cos(longitudeDifference);

    let bearing = this.toDegrees(Math.atan2(y, x));

    // Normalize to 0–360 degrees.
    bearing = (bearing + 360) % 360;

    return Number(bearing.toFixed(2));
  }
}

const instance = new QiblaService();
module.exports = {
  QiblaService,
  instance,
  calculateQiblaDirection: instance.calculateQiblaDirection.bind(instance),
  KAABA_LATITUDE: instance.KAABA_LATITUDE,
  KAABA_LONGITUDE: instance.KAABA_LONGITUDE,
};
