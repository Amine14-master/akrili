
// Import the functions you need from the SDKs you need
import { initializeApp } from "firebase/app";
import { getAnalytics } from "firebase/analytics";
// TODO: Add SDKs for Firebase products that you want to use
// https://firebase.google.com/docs/web/setup#available-libraries

// Your web app's Firebase configuration
// For Firebase JS SDK v7.20.0 and later, measurementId is optional
const firebaseConfig = {
  apiKey: "AIzaSyAGE7hBn-9Dlhdfh6MK_0hvMlJJkHoIjWU",
  authDomain: "imonow.firebaseapp.com",
  databaseURL: "https://imonow-default-rtdb.firebaseio.com",
  projectId: "imonow",
  storageBucket: "imonow.firebasestorage.app",
  messagingSenderId: "568266456014",
  appId: "1:568266456014:web:e09ca3fee027747194499f",
  measurementId: "G-P2C1RHCQS7"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);
const analytics = getAnalytics(app);