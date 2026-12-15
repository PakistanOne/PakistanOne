const { ManagerProfile } = require('./ManagerProfile');
class MosqueManager {
    constructor(id, mosque, userId) {
        this.id = id;
        this.mosque = mosque;
        this.userId = userId;
    }
    isUser(userId) {
        return String(this.userId) === String(userId);
    }
    scheduleIdentity() {
        return { mosque: this.mosque.id, manager: this.id };
    }
    static readProfile(body) {
        return new ManagerProfile(ManagerProfile.readText(body, 'name', 80), ManagerProfile.readText(body, 'affiliation', 150), ManagerProfile.readText(body, 'reason', 500), ManagerProfile.readNearby(body.livesNearby));
    }
}
MosqueManager.approvedFilter = { status: 'approved', isActive: true };
MosqueManager.ranking = { averageRating: -1, ratingCount: -1, createdAt: 1, _id: 1 };

module.exports = { MosqueManager };
