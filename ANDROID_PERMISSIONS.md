# Android Permissions Declaration for Play Store

## Required Permissions

### Usage Access Permission
**Permission**: `android.permission.PACKAGE_USAGE_STATS`
**Justification**: TrackGrid requires this permission to monitor app usage patterns and provide screen time analytics. This data helps users understand their digital habits and set healthy usage goals.

**Use Case**: 
- Track daily app usage time
- Monitor screen unlock frequency
- Generate usage reports and insights
- Set app time limits and notifications

### Physical Activity Permission
**Permission**: `android.permission.ACTIVITY_RECOGNITION`
**Justification**: Essential for automatic detection of physical activities like walking, running, and cycling to provide accurate fitness tracking.

### Location Permission
**Permission**: `android.permission.ACCESS_FINE_LOCATION`
**Justification**: Required for GPS tracking during outdoor activities to calculate distance, pace, and route mapping for fitness activities.

### Body Sensors Permission
**Permission**: `android.permission.BODY_SENSORS`
**Justification**: Needed to access heart rate data from device sensors or connected wearables for comprehensive fitness monitoring.

## Data Handling Declaration

### Data Types Collected:
1. **App Activity** - App usage statistics, screen time data
2. **Location** - GPS coordinates during fitness activities
3. **Health and Fitness** - Steps, heart rate, activity duration
4. **Device Information** - Device type, OS version for compatibility

### Data Usage:
- **Personal Analytics**: Generate user insights and reports
- **App Functionality**: Core features require this data
- **No Advertising**: Data is not used for advertising purposes
- **No Third-Party Sharing**: Data remains on user's device

### Data Security:
- Local encryption of sensitive data
- No cloud storage without explicit consent
- User can delete all data anytime
- Compliance with GDPR and privacy regulations

## Special Permission Request Template

**For Google Play Console:**

"TrackGrid is a digital wellness and fitness tracking application that helps users monitor their screen time and physical activity patterns. We request the Usage Access permission to provide core functionality of tracking app usage statistics, which is essential for our digital wellness features. All data is processed locally and encrypted for user privacy. Users have full control over their data and can revoke permissions at any time."