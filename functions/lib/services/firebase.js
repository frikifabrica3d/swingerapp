"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.getAdmin = getAdmin;
exports.getFirestore = getFirestore;
exports.getMessaging = getMessaging;
const admin = require("firebase-admin");
// Inicialización lazy para mejor performance en cold starts
let adminInitialized = false;
function getAdmin() {
    if (!adminInitialized) {
        admin.initializeApp();
        adminInitialized = true;
    }
    return admin;
}
function getFirestore() {
    return getAdmin().firestore();
}
function getMessaging() {
    return getAdmin().messaging();
}
//# sourceMappingURL=firebase.js.map