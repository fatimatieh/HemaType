const express = require("express");
const cors = require("cors");
const admin = require("firebase-admin");

const app = express();
app.use(cors());
app.use(express.json());

// ✅ Step A: load Firebase Admin key (we will add the key in the next step)
const serviceAccount = require("./serviceAccountKey.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

// ✅ Health check (to confirm server is running)
app.get("/", (req, res) => {
  res.send("Notify server is running ✅");
});

// ✅ Send blood alert to citizens (by bloodGroup + city)
app.post("/send-blood-alert", async (req, res) => {
  try {
    const { bloodGroup, city } = req.body;

    if (!bloodGroup || !city) {
      return res.status(400).json({
        ok: false,
        message: "bloodGroup and city are required",
      });
    }

    // 1) Find matching citizens
    const snapshot = await admin.firestore()
      .collection("citizens")
      .where("bloodGroup", "==", bloodGroup)
      .where("city", "==", city)
      .get();

    if (snapshot.empty) {
      return res.json({ ok: true, sent: 0, message: "No matching citizens" });
    }

    // 2) Collect FCM tokens
    const tokens = [];
    snapshot.forEach((doc) => {
      const token = doc.data().fcmToken;
      if (token) tokens.push(token);
    });

    if (tokens.length === 0) {
      return res.json({ ok: true, sent: 0, message: "No tokens found" });
    }

    // 3) Send notification
    const message = {
      notification: {
        title: "Urgent Blood Request 🚨",
        body: `Hospital needs ${bloodGroup} blood in ${city}. Please donate if you can.`,
      },
      android: {
        priority: "high",
        notification: {
          channelId: "blood_alerts", // ✅ force your channel
          sound: "default",
        },
      },
      tokens: tokens,
    };


    const response = await admin.messaging().sendEachForMulticast(message);

    return res.json({
      ok: true,
      sent: response.successCount,
      failed: response.failureCount,
    });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ ok: false, error: String(err) });
  }
});

// ✅ Start server
const PORT = 5000;
app.listen(PORT, () => {
  console.log(`✅ Notify server running on http://localhost:${PORT}`);
});
