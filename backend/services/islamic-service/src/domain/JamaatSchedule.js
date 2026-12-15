const PRAYERS = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
class JamaatSchedule {
    constructor(manager, date, times) {
        this.manager = manager;
        this.date = date;
        this.times = times;
    }
    toUpdate() {
        return { ...this.manager.scheduleIdentity(), date: this.date, times: JamaatSchedule.suppliedTimes(this.times) };
    }
    static suppliedTimes(times) {
        const update = {};
        for (const prayer of PRAYERS) {
            const time = times[prayer];
            if (time !== null && time !== undefined)
                update[prayer] = time;
        }
        return update;
    }
}

module.exports = { PRAYERS, JamaatSchedule };
