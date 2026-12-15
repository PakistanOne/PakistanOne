class Mosque {
    constructor(id) {
        this.id = id;
    }
    static registrationData(name, address, latitude, longitude, registeredBy) {
        return {
            name: name.trim(),
            address: typeof address === 'string' ? address.trim() : '',
            location: { type: 'Point', coordinates: [longitude, latitude] },
            registeredBy,
        };
    }
}

module.exports = { Mosque };
