# Data Persistence Fixes

## Problem
User data (dashboard changes, challenge acceptances, screen time adjustments) was not being saved when logging out and logging back in.

## Root Causes
1. **CloudKitViewModel loaded before authentication** - Tried to fetch data before user was logged in
2. **No local persistence** - Changes were only stored in memory, not persisted to disk
3. **onChange modifiers unreliable** - Array changes didn't always trigger saves
4. **No save on challenge acceptance** - ChallengesView modified data but didn't trigger saves

## Solutions Implemented

### 1. Created DashboardDataManager (`Backend/Services/DashboardDataManager.swift`)
- Uses UserDefaults for reliable local persistence
- Stores data per user ID (prevents data bleeding between accounts)
- Saves/loads all dashboard properties including apps array

### 2. Updated DashboardView
- **Load on appear**: Loads saved data for current user when dashboard appears
- **Auto-save on changes**: Multiple `.onChange` modifiers detect changes to:
  - `dashboardData.apps` (screen time changes)
  - `dashboardData.dailyStreak` (check-ins)
  - `dashboardData.coinBalance` (coin changes)
  - `dashboardData.screenTimeGoal` (goal changes)
- **Save on challenge dismiss**: When ChallengesView closes, saves all changes

### 3. Updated ChallengesView
- Added `onDismiss` callback parameter
- Calls callback when view disappears to trigger save
- Challenge acceptances now persist properly

### 4. Fixed CloudKitViewModel Initialization
- No longer auto-loads data on init
- Listens for `.userDidLogin` notification
- Only loads data after user is authenticated

### 5. Added Authentication Notifications
- **`.userDidLogin`**: Posted when user successfully authenticates
  - Sign up
  - Sign in (username/password)
  - Sign in with Apple
  - Auto-login (all methods)
- **`.userDidLogout`**: Posted when user signs out
  - Triggers data cleanup

### 6. Made AppScreenTime Codable
- Added `Codable` conformance
- Added explicit initializer
- Changed `id` from computed to stored property (required for Codable)

## How It Works Now

### On Sign Up / Sign In:
1. User authenticates
2. AuthenticationManager posts `.userDidLogin` notification
3. DashboardView loads saved data for that user ID
4. If no saved data exists, uses default mock data

### On Data Changes:
1. User makes changes (check-in, adjust screen time, accept challenge)
2. `.onChange` modifier detects the change
3. DashboardDataManager saves all data to UserDefaults
4. Data is keyed by user ID (e.g., `user_abc123_dailyStreak`)

### On Logout:
1. User taps "Sign Out"
2. AuthenticationManager posts `.userDidLogout` notification
3. CloudKitViewModel clears its cached data
4. UserDefaults keeps the data (for next login)

### On Next Login:
1. User logs back in with same account
2. DashboardView loads data from UserDefaults
3. All previous changes are restored

## Testing Instructions

### Test 1: Basic Persistence
1. Sign in or create an account
2. Do the daily check-in (streak +1, coins +10)
3. Note your streak and coin values
4. Sign out
5. Sign back in with the same account
6. **Expected**: Streak and coins are still the same values

### Test 2: Screen Time Changes
1. Sign in
2. Go to an app and adjust the time used (+ or - buttons)
3. Change the limit for an app
4. Sign out
5. Sign back in
6. **Expected**: Screen time changes are preserved

### Test 3: Challenge Acceptance
1. Sign in
2. Open Challenges
3. Accept a challenge that reduces screen time
4. Note the new screen time limit
5. Close Challenges modal
6. Sign out
7. Sign back in
8. **Expected**: Screen time limit is still reduced

### Test 4: Multiple Accounts
1. Sign in with Account A
2. Make some changes (check-in, adjust screen time)
3. Sign out
4. Create or sign in with Account B
5. **Expected**: Account B starts fresh, no data from Account A
6. Sign out from Account B
7. Sign back in with Account A
8. **Expected**: Account A has its original data preserved

## Files Modified

- `Backend/Services/DashboardDataManager.swift` (NEW)
- `Backend/ViewModels/CloudKitViewModel.swift`
- `Models/DashboardModels.swift`
- `DashboardView.swift`
- `ChallengesView.swift`
- `Authentication/Services/AuthenticationManager.swift`

## Technical Details

### UserDefaults Keys Format
```
user_{userId}_dailyStreak
user_{userId}_coinBalance
user_{userId}_screenTimeGoal
user_{userId}_currentScreenTime
user_{userId}_isDailyCheckInAvailable
user_{userId}_apps  (JSON encoded)
user_{userId}_isGardenSetup
```

### Notification Flow
```
Sign In → .userDidLogin → CloudKitViewModel.loadUserData()
                       → DashboardView.loadDashboardData()

Sign Out → .userDidLogout → CloudKitViewModel.clearAllData()
```

### Data Encoding
Apps array is encoded to JSON using JSONEncoder before saving to UserDefaults, ensuring complex structures are preserved.

## Future Improvements

1. **Sync with CloudKit** - Currently using UserDefaults. Can add CloudKit sync for cross-device data
2. **Periodic auto-save** - Currently saves on every change. Could batch saves to improve performance
3. **Data migration** - If data structure changes, implement migration logic
4. **Encryption** - Consider encrypting sensitive data in UserDefaults
