const { MongoClient } = require('mongodb');
const dns = require('dns');
dns.setServers(['8.8.8.8', '8.8.4.4']);

const uri = process.env.MONGO_URI;
if (!uri) throw new Error('MONGO_URI is required');

async function run() {
    const client = new MongoClient(uri);
    try {
        await client.connect();
        console.log("Connected correctly to server");
        const adminDb = client.db('test').admin();
        const { databases } = await adminDb.listDatabases();
        
        for (let dbInfo of databases) {
            console.log(`- ${dbInfo.name}`);
            const db = client.db(dbInfo.name);
            const collections = await db.listCollections().toArray();
            for (let c of collections) {
                const count = await db.collection(c.name).countDocuments();
                console.log(`  -> ${c.name} (${count} documents)`);
            }
        }
    } catch (err) {
        console.error(err);
    } finally {
        await client.close();
    }
}
run();
