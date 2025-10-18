/**
 * Firebase Cloud Functions for Elderlyze App
 * 
 * This file contains Cloud Functions that handle:
 * 1. Sending medicine reminder notifications via FCM
 * 2. Sending test notifications
 * 
 * Deploy with: firebase deploy --only functions
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

/**
 * Send medicine reminder notifications
 * Runs every 1 minute to check for due reminders
 * 
 * This function:
 * 1. Gets all users from Firestore
 * 2. For each user, gets their medicines
 * 3. Checks if any medicine reminder time matches current time
 * 4. Sends FCM notification to user's device
 * 5. Only sends to users with reminders enabled
 */
exports.sendMedicineReminder = functions.pubsub
  .schedule('every 1 minutes')
  .onRun(async (context) => {
    try {
      const db = admin.firestore();
      const messaging = admin.messaging();
      
      console.log('🔔 Starting medicine reminder check...');
      
      // Get all users
      const usersSnapshot = await db.collection('users').get();
      console.log(`📊 Found ${usersSnapshot.size} users`);
      
      let notificationsSent = 0;
      
      for (const userDoc of usersSnapshot.docs) {
        const userData = userDoc.data();
        const userId = userDoc.id;
        const fcmToken = userData.fcmToken;
        
        if (!fcmToken) {
          console.log(`⚠️ No FCM token for user: ${userId}`);
          continue;
        }
        
        // Get user's medicines with reminders enabled
        const medicinesSnapshot = await db
          .collection('users')
          .doc(userId)
          .collection('medicines')
          .where('remindersEnabled', '==', true)
          .get();
        
        console.log(`📋 User ${userId} has ${medicinesSnapshot.size} medicines with reminders`);

        // Get current time in Pakistan Standard Time (PKT - UTC+5)
        const now = new Date();
        const pktTime = new Date(now.toLocaleString('en-US', { timeZone: 'Asia/Karachi' }));
        const currentTime = `${String(pktTime.getHours()).padStart(2, '0')}:${String(pktTime.getMinutes()).padStart(2, '0')}`;

        console.log(`⏰ Current PKT time: ${currentTime}`);
        
        for (const medicineDoc of medicinesSnapshot.docs) {
          const medicine = medicineDoc.data();
          
          // Check if any reminder time matches current time
          if (!medicine.times || !Array.isArray(medicine.times)) {
            console.log(`⚠️ Invalid times for medicine: ${medicine.name}`);
            continue;
          }
          
          if (medicine.times.includes(currentTime)) {
            // Check if within date range
            const startDate = medicine.startDate ? new Date(medicine.startDate) : null;
            const endDate = medicine.endDate ? new Date(medicine.endDate) : null;
            
            if (startDate && now < startDate) {
              console.log(`⏭️ Medicine ${medicine.name} hasn't started yet`);
              continue;
            }
            
            if (endDate && now > endDate) {
              console.log(`⏭️ Medicine ${medicine.name} has ended`);
              continue;
            }
            
            // Send notification
            try {
              const response = await messaging.send({
                token: fcmToken,
                notification: {
                  title: '💊 Medicine Reminder',
                  body: `${medicine.name} - ${medicine.mealTiming}`,
                },
                data: {
                  medicineId: medicine.id,
                  userId: userId,
                  type: 'medicine_reminder',
                  medicineName: medicine.name,
                  mealTiming: medicine.mealTiming,
                  click_action: 'FLUTTER_NOTIFICATION_CLICK',
                },
                android: {
                  priority: 'high',
                  ttl: 3600,
                  notification: {
                    title: '💊 Medicine Reminder',
                    body: `${medicine.name} - ${medicine.mealTiming}`,
                    sound: 'notification',
                    channelId: 'medicine_reminders',
                    clickAction: 'FLUTTER_NOTIFICATION_CLICK',
                    tag: `medicine_${medicine.id}`,
                    color: '#FF6B6B',
                    priority: 'high',
                    defaultSound: true,
                    defaultVibrateTimings: true,
                  },
                },
                apns: {
                  headers: {
                    'apns-priority': '10',
                  },
                  payload: {
                    aps: {
                      alert: {
                        title: '💊 Medicine Reminder',
                        body: `${medicine.name} - ${medicine.mealTiming}`,
                      },
                      sound: 'default',
                      badge: 1,
                      'mutable-content': true,
                      'content-available': 1,
                    },
                  },
                },
              });
              
              console.log(`✅ Notification sent to ${userId} for ${medicine.name} (Response: ${response})`);
              notificationsSent++;
              
              // Update medicine document with last reminder sent time
              await db
                .collection('users')
                .doc(userId)
                .collection('medicines')
                .doc(medicine.id)
                .update({
                  lastReminderSent: admin.firestore.FieldValue.serverTimestamp(),
                });
              
            } catch (error) {
              console.error(`❌ Error sending notification to ${userId}: ${error.message}`);
            }
          }
        }
      }
      
      console.log(`✅ Medicine reminder check complete. Sent ${notificationsSent} notifications`);
      return null;
      
    } catch (error) {
      console.error('❌ Error in sendMedicineReminder:', error);
      return null;
    }
  });

/**
 * Send test notification (for testing)
 * 
 * Call from app using:
 * final result = await FirebaseFunctions.instance
 *   .httpsCallable('sendTestNotification')
 *   .call();
 */
exports.sendTestNotification = functions.https.onCall(async (data, context) => {
  // Check if user is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated'
    );
  }
  
  const userId = context.auth.uid;
  const db = admin.firestore();
  const messaging = admin.messaging();
  
  try {
    console.log(`🧪 Sending test notification to user: ${userId}`);
    
    // Get user's FCM token
    const userDoc = await db.collection('users').doc(userId).get();
    
    if (!userDoc.exists) {
      throw new functions.https.HttpsError(
        'not-found',
        'User document not found'
      );
    }
    
    const fcmToken = userDoc.data()?.fcmToken;
    
    if (!fcmToken) {
      throw new functions.https.HttpsError(
        'not-found',
        'FCM token not found for user. Please login again.'
      );
    }
    
    // Send test notification
    const response = await messaging.send({
      token: fcmToken,
      notification: {
        title: '🧪 Test Notification',
        body: 'This is a test notification from Elderlyze',
      },
      data: {
        type: 'test',
        timestamp: new Date().toISOString(),
      },
      android: {
        priority: 'high',
        notification: {
          sound: 'notification',
          channelId: 'medicine_reminders',
        },
      },
      apns: {
        payload: {
          aps: {
            sound: 'notification.aiff',
            badge: 1,
            alert: {
              title: '🧪 Test Notification',
              body: 'This is a test notification from Elderlyze',
            },
          },
        },
      },
    });
    
    console.log(`✅ Test notification sent successfully (Response: ${response})`);
    
    return {
      success: true,
      message: 'Test notification sent successfully',
      response: response,
    };
    
  } catch (error) {
    console.error(`❌ Error sending test notification: ${error.message}`);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

/**
 * Update user FCM token
 * Called when user logs in or token refreshes
 */
exports.updateUserFCMToken = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'User must be authenticated'
    );
  }
  
  const userId = context.auth.uid;
  const newToken = data.token;
  
  if (!newToken) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'FCM token is required'
    );
  }
  
  try {
    const db = admin.firestore();
    
    await db.collection('users').doc(userId).update({
      fcmToken: newToken,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    
    console.log(`✅ FCM token updated for user: ${userId}`);
    
    return {
      success: true,
      message: 'FCM token updated successfully',
    };
    
  } catch (error) {
    console.error(`❌ Error updating FCM token: ${error.message}`);
    throw new functions.https.HttpsError('internal', error.message);
  }
});

