class ManagerProfile {
    constructor(name, affiliation, reason, livesNearby) {
        this.name = name;
        this.affiliation = affiliation;
        this.reason = reason;
        this.livesNearby = livesNearby;
    }
    static readText(body, field, limit) {
        const value = body[field];
        if (typeof value !== 'string' || !value.trim() || value.trim().length > limit) {
            throw new RangeError(`Enter a valid ${field} (up to ${limit} characters).`);
        }
        return value.trim();
    }
    static readNearby(value) {
        if (typeof value !== 'boolean') {
            throw new RangeError('Indicate whether you live near the mosque.');
        }
        return value;
    }
}

module.exports = { ManagerProfile };
