require("dotenv").config();
const app = require("./app");
const mongoose = require("mongoose");

const port = Number(process.env.PORT) || 4000;
const mongoUri = process.env.MONGODB_URI || "mongodb://127.0.0.1:27017/electric_track";

async function start() {
  await mongoose.connect(mongoUri);
  app.listen(port, () => {
    console.log(`Electric Track API listening on http://localhost:${port}`);
  });
}

start().catch((error) => {
  console.error("Could not start the API. Check that MongoDB is reachable.", error);
  process.exitCode = 1;
});
