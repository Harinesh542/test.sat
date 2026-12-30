require("dotenv").config();
const mongoose = require("mongoose");
const Station = require("./models/Station");

const sampleStations = [
  {
    name: "Central Plaza Charging Hub",
    address: "12 Market Street, Bengaluru",
    lat: 12.9716,
    lng: 77.5946,
    connectors: [
      { type: "CCS2", powerKw: 120, available: 3, total: 4 },
      { type: "Type 2", powerKw: 22, available: 2, total: 2 },
    ],
    pricePerKwh: 18,
    openingHours: "Open 24 hours",
    status: "open",
    amenities: ["Cafe", "Restroom"],
    userNotes: ["Sample note: chargers are near the main entrance."],
  },
  {
    name: "Riverside Mall",
    address: "8 Riverside Road, Bengaluru",
    lat: 12.9352,
    lng: 77.6245,
    connectors: [{ type: "CCS2", powerKw: 60, available: 0, total: 3 }],
    pricePerKwh: 16.5,
    openingHours: "06:00-23:00",
    status: "open",
    amenities: ["Shopping", "Parking"],
  },
  {
    name: "Airport Express Stop",
    address: "Terminal Access Road, Bengaluru",
    lat: 13.1986,
    lng: 77.7066,
    connectors: [{ type: "CHAdeMO", powerKw: 50, available: 1, total: 2 }],
    pricePerKwh: 20,
    openingHours: "Open 24 hours",
    status: "open",
    amenities: ["Restroom", "Food"],
  },
];

async function seed() {
  await mongoose.connect(
    process.env.MONGODB_URI || "mongodb://127.0.0.1:27017/electric_track",
  );
  await Station.deleteMany({});
  await Station.insertMany(sampleStations);
  console.log(`Inserted ${sampleStations.length} sample stations.`);
}

seed()
  .catch((error) => {
    console.error("Could not seed MongoDB.", error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await mongoose.disconnect();
  });
