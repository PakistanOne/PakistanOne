class SilentReminder {
    constructor(mosque, userId, notifyBeforeMinutes, restoreAfterMinutes) {
        this.mosque = mosque;
        this.userId = userId;
        this.notifyBeforeMinutes = notifyBeforeMinutes;
        this.restoreAfterMinutes = restoreAfterMinutes;
    }
    static isValidMinutes(minutes) {
        return Number.isInteger(minutes) && minutes >= 1 && minutes <= 60;
    }
    ownerFilter() {
        return { userId: this.userId, mosque: this.mosque.id };
    }
    enabledSettings() {
        return {
            isEnabled: true,
            notifyBeforeMinutes: this.notifyBeforeMinutes,
            restoreAfterMinutes: this.restoreAfterMinutes,
        };
    }
}

module.exports = { SilentReminder };
