import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import * as jwt from "jsonwebtoken";

admin.initializeApp();

/**
 * Mints a short-lived JWT for gym entry.
 * TTL: 30 seconds.
 * 
 * Migrated to Gen 2 API.
 * Per payment_gatekeeper skill: only "active" users can access this.
 */
export const generateQrToken = onCall(async (request) => {
  // 1. Authenticate user
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "User must be logged in."
    );
  }

  const uid = request.auth.uid;

  // 2. Resolve user membership status from Firestore
  const userDoc = await admin.firestore().collection("users").doc(uid).get();
  const userData = userDoc.data();

  if (!userDoc.exists || !userData) {
    throw new HttpsError("not-found", "User doc not found.");
  }

  // 3. Gate access: accommodate both 'membership_status' (app default) and manual 'status'
  const status = userData.membership_status || userData.status;
  const subType = userData.subscription_type;

  if (status !== "active") {
    throw new HttpsError(
      "permission-denied",
      "Membership is not active."
    );
  }

  // 4. Generate JWT
  const secret = process.env.JWT_SECRET || "fallback_secret_for_dev";
  const token = jwt.sign(
    {
      uid,
      iat: Math.floor(Date.now() / 1000),
      exp: Math.floor(Date.now() / 1000) + 30, // 30 second expiry
    },
    secret
  );

  return { token };
});
