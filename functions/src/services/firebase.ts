
import * as admin from 'firebase-admin';


// Inicialización lazy para mejor performance en cold starts
let adminInitialized = false;

export function getAdmin() {
    if (!adminInitialized) {
        admin.initializeApp();
        adminInitialized = true;
    }
    return admin;
}

export function getFirestore() {
    return getAdmin().firestore();
}

export function getMessaging() {
    return getAdmin().messaging();
}
