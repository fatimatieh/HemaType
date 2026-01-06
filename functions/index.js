const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

exports.sendBloodAlert = functions.https.onCall(async (data, context) => {
  const {bloodGroup, city} = data;

  if (!bloodGroup || !city) {
    throw new functions.https.HttpsError(
        "invalid-argument",
        "bloodGroup and city are required",
    );
  }

  // 1) Find matching citizens
  const snapshot = await db
      .collection("citizens")
      .where("bloodGroup", "==", bloodGroup)
      .where("city", "==", city)
      .get();

  if (snapshot.empty) {
    return {sent: 0};
  }

  // 2) Collect tokens
  const tokens = [];
  snapshot.forEach((doc) => {
    const token = doc.data().fcmToken;
    if (token) tokens.push(token);
  });

  if (tokens.length === 0) {
    return {sent: 0};
  }

  // 3) Send notification
  const message = {
    notification: {
      title: "Urgent Blood Request 🚨",
      body:
        "Hospital needs " +
        bloodGroup +
        " blood in " +
        city +
        ". Please donate if you can.",
    },
    tokens: tokens,
  };

  const response = await admin.messaging().sendEachForMulticast(message);

  return {
    sent: response.successCount,
    failed: response.failureCount,
  };
});
