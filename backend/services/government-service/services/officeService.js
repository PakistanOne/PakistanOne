const officeRepository = require('../repositories/officeRepository');

class OfficeQueryError extends Error {}

class OfficeService {
  constructor(repository = officeRepository, timeZone = 'Asia/Karachi') {
    this.officeRepository = repository;
    this.timeZone = timeZone;
    this.days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  }

  radians(value) { return value * Math.PI / 180; }

  haversineDistance(lat, lng, location) {
    const a = Math.sin(this.radians(location.lat - lat) / 2) ** 2 +
      Math.cos(this.radians(lat)) * Math.cos(this.radians(location.lat)) *
      Math.sin(this.radians(location.lng - lng) / 2) ** 2;
    return 6371 * 2 * Math.asin(Math.sqrt(Math.min(1, Math.max(0, a))));
  }

  parseTime(value) {
    if (!/^([01]\d|2[0-3]):[0-5]\d$/.test(value || '')) return null;
    const [hour, minute] = value.split(':').map(Number);
    return hour * 60 + minute;
  }

  isCurrentlyOpen(openingHours = [], now = new Date()) {
    const parts = Object.fromEntries(new Intl.DateTimeFormat('en-US', {
      timeZone: this.timeZone, weekday: 'long', hour: '2-digit', minute: '2-digit', hourCycle: 'h23',
    }).formatToParts(now).map(part => [part.type, part.value]));
    const today = this.days.indexOf(parts.weekday);
    const minutes = Number(parts.hour) * 60 + Number(parts.minute);
    return openingHours.some(({ day, open, close }) => {
      const dayIndex = this.days.findIndex(value => value.toLowerCase() === String(day).toLowerCase());
      const start = this.parseTime(open);
      const end = this.parseTime(close);
      if (dayIndex < 0 || start === null || end === null || start === end) return false;
      if (start < end) return dayIndex === today && minutes >= start && minutes < end;
      return (dayIndex === today && minutes >= start) ||
        ((dayIndex + 1) % 7 === today && minutes < end);
    });
  }

  validNumber(value) {
    return (typeof value === 'number' || (typeof value === 'string' && value.trim() !== '')) &&
      Number.isFinite(Number(value));
  }

  async getNearbyOffices(lat, lng, serviceId) {
    if (!this.validNumber(lat) || !this.validNumber(lng) || Math.abs(Number(lat)) > 90 ||
        Math.abs(Number(lng)) > 180 || typeof serviceId !== 'string' || !serviceId.trim()) {
      throw new OfficeQueryError('lat (-90 to 90), lng (-180 to 180) and serviceId are required.');
    }
    const offices = await this.officeRepository.findByServiceCapability(serviceId.trim());
    const now = new Date();
    return offices
      .filter(office => office.servicesSupported.includes(serviceId.trim()))
      .map(office => office.toObject ? office.toObject() : office)
      .filter(office => Number.isFinite(office.location?.lat) && Math.abs(office.location.lat) <= 90 &&
        Number.isFinite(office.location?.lng) && Math.abs(office.location.lng) <= 180)
      .map(office => ({ ...office,
        distanceKm: this.haversineDistance(Number(lat), Number(lng), office.location),
        isOpen: this.isCurrentlyOpen(office.openingHours, now),
      }))
      .sort((a, b) => a.distanceKm - b.distanceKm ||
        (a.estimatedWaitTime ?? Infinity) - (b.estimatedWaitTime ?? Infinity));
  }
}

const officeService = new OfficeService();
module.exports = {
  OfficeService,
  OfficeQueryError,
  officeService,
  getNearbyOffices: officeService.getNearbyOffices.bind(officeService),
  haversineDistance: officeService.haversineDistance.bind(officeService),
  isCurrentlyOpen: officeService.isCurrentlyOpen.bind(officeService),
};
