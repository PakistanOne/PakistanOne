const jwt = require('jsonwebtoken');
require('dotenv').config();

class InternalIdentityVerifier {
  BASE_URL = `http://localhost:${process.env.PORT || 5002}`;
  constructor() {
    const secret = process.env.JWT_SECRET;
    if (!secret) throw new Error('JWT_SECRET must be configured.');
    this.validTokenMatchingUser = jwt.sign({ id: 'user123' }, secret, { expiresIn: '1h' });
    this.validTokenMismatchedUser = jwt.sign({ id: 'user999' }, secret, { expiresIn: '1h' });
  }

  async runTests() {
    console.log('--- Setting up profile (POST /identity/profile) ---');
    try {
      const resCreate = await fetch(`${this.BASE_URL}/identity/profile`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${this.validTokenMatchingUser}`
        },
        body: JSON.stringify({
          personalInfo: { fullName: 'Test User' },
          nationalIdentity: { cnic: '12345-1234567-1' }
        })
      });
      const createData = await resCreate.json();
      console.log(`Create profile status: ${resCreate.status}`);
      console.log(`Response:`, createData);
    } catch(e) {
      console.log("Create profile failed", e.message);
    }

    console.log('\n--- Test 1: Valid token + matching userId ---');
    try {
      const res1 = await fetch(`${this.BASE_URL}/internal/identity/user123`, {
        method: 'GET',
        headers: { 'Authorization': `Bearer ${this.validTokenMatchingUser}` }
      });
      const data1 = await res1.json();
      console.log(`Status: ${res1.status}`); // Expect 200
      console.log(`Response:`, data1);
    } catch (e) { console.log(e.message); }

    console.log('\n--- Test 2: Valid token + mismatched userId ---');
    try {
      const res2 = await fetch(`${this.BASE_URL}/internal/identity/user123`, {
        method: 'GET',
        headers: { 'Authorization': `Bearer ${this.validTokenMismatchedUser}` }
      });
      const data2 = await res2.json();
      console.log(`Status: ${res2.status}`); // Expect 403
      console.log(`Response:`, data2);
    } catch (e) { console.log(e.message); }

    console.log('\n--- Test 3: Missing token ---');
    try {
      const res3 = await fetch(`${this.BASE_URL}/internal/identity/user123`, {
        method: 'GET'
      });
      const data3 = await res3.json();
      console.log(`Status: ${res3.status}`); // Expect 401
      console.log(`Response:`, data3);
    } catch (e) { console.log(e.message); }
  }
}

const instance = new InternalIdentityVerifier();

instance.runTests();
