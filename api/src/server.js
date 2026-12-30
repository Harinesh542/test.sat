require("dotenv").config();
const app = require("./app");
const mongoose = require("mongoose");

const port = Number(process.env.PORT) || 4000;
const mongoUri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017/electric_track";

async function start() {
  if (!process.env.JWT_SECRET || process.env.JWT_SECRET.length < 32) {
    throw new Error("Set JWT_SECRET to a random secret of at least 32 characters.");
  }
  await mongoose.connect(mongoUri);
  const server = app.listen(port, () => {
    console.log(`Electric Track API listening on http://localhost:${port}`);
  });
  return server;
}

if (require.main === module) {
  start().catch((error) => {
    console.error("Could not start the API. Check that MongoDB is reachable.", error);
    process.exitCode = 1;
  });
}

module.exports = { start };
