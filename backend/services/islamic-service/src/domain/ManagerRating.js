class ManagerRating {
    constructor(manager, userId, rating) {
        this.manager = manager;
        this.userId = userId;
        this.rating = rating;
    }
    static isValid(value) {
        return Number.isInteger(value) && value >= 1 && value <= 5;
    }
    isSelfRating() {
        return this.manager.isUser(this.userId);
    }
    toRecord() {
        return { ...this.manager.scheduleIdentity(), userId: this.userId, rating: this.rating };
    }
}

module.exports = { ManagerRating };
