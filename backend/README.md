# PakistanOne Backend Architecture & Contribution Guide

Welcome to the **PakistanOne** backend repository! To ensure our application is scalable, maintainable, and easy to divide among team members, we are using a **Microservices Architecture**.

Unlike a traditional monolith where all code is stuffed into one massive server, our backend is divided into tiny, independent servers (microservices) that talk to a central gateway.

Please read this document carefully before modifying the backend or creating new services.

---

## 1. Directory Structure Overview

```text
backend/
├── api-gateway/       # The central router (Port 3000)
└── services/          # The independent microservices
    ├── auth-service/        # Handles login, signup, OTPs (Port 3001)
    └── education-service/   # Handles university recommendations (Port 3002)
```

---

## 2. How the Architecture Works

### 🚦 The API Gateway (`api-gateway/`)
Think of the API Gateway as the "Front Door" of our backend. 
- The Flutter app **only** ever talks to the API Gateway on **Port 3000**.
- The gateway looks at the URL and proxies the request to the correct microservice.
- **Example:** If the Flutter app requests `http://localhost:3000/api/auth/login`, the Gateway receives it and forwards it to the Auth Service running secretly on Port 3001.

### 🏭 The Microservices (`services/`)
Each service inside the `services/` folder is a completely independent Node.js application.
- They have their own `package.json` and dependencies.
- They have their own `.env` file.
- They have their own MongoDB connection.
- They run on their own unique port (e.g., 3001, 3002).

---

## 3. How to Create a New Microservice (e.g., `<FeatureName> Service`)

When it's time to build a new module (like Health, Daily Life, or Government), follow these exact steps:

### Step 1: Create the isolated service
1. Create a new folder: `backend/services/<feature>-service/`
2. Initialize it: `cd <feature>-service && npm init -y`
3. Install dependencies: `npm install express mongoose dotenv cors`
4. Set up an `index.js` or `server.js` to run on a **brand new port** (e.g., **Port 3003, 3004, etc.**).
5. Create a `.env` file specific to this service with its own `MONGO_URI`.

> [!WARNING]  
> **Golden Rule of Microservices:** A new service should NEVER try to directly read the database or files of an existing service. If it needs cross-domain data, it should request it via HTTP through the gateway or rely on auth tokens.

### Step 2: Register it with the API Gateway
Once your `<feature>-service` is running on its unique port, you must tell the "Front Door" how to reach it.

Open `backend/api-gateway/server.js` and add a new proxy route:
```javascript
app.use('/api/<feature>', createProxyMiddleware({ 
    target: 'http://localhost:<YOUR_NEW_PORT>', // e.g., 3003
    changeOrigin: true 
}));
```
Now, the Flutter app can reach your new service at `http://localhost:3000/api/<feature>/...`!

---

## 4. How to Run the Backend Locally

Because we have multiple independent servers, you must start **all of them** in separate terminal windows for the app to function properly.

1. **Terminal 1 (Auth):**
   ```bash
   cd backend/services/auth-service
   node server.js
   ```
2. **Terminal 2 (Education):**
   ```bash
   cd backend/services/education-service
   node server.js
   ```
3. **Terminal 3 (API Gateway):**
   ```bash
   cd backend/api-gateway
   node server.js
   ```

*(In the future, we may add a script to start all of them with one command, but for development, running them separately allows you to see the error logs for each specific service clearly).*

---

## 5. Development Rules & Best Practices

- **Keep it modular:** Do not build a massive "User/Health/Government/Education" service. If the domain is different, it gets a new microservice.
- **Port Management:** Keep track of your ports!
  - `3000`: API Gateway
  - `3001`: Auth Service
  - `3002`: Education Service
  - `3003`: (Available for next service)
- **Environment Variables:** Never commit `.env` files to GitHub. If you add a new environment variable, tell the team so they can add it to their local machines. If someone is getting `ECONNREFUSED` errors connecting to MongoDB locally, remind them to add the DNS fix `dns.setServers(['8.8.8.8']);` to their mongoose connection config!

Happy building! 🚀
