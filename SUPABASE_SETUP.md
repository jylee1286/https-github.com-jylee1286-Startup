# Supabase Setup Guide

## ⚠️ Important: Your Project Structure

Your project is an **iOS app**, not a library. Do NOT convert it to a Swift Package or you'll break your app.

Instead, **add Supabase as a dependency** to your existing Xcode project.

---

## Step-by-Step Setup

### 1. Add Supabase to Your Xcode Project

**Option A: Via Xcode GUI (Recommended)**
1. Open your project:
   ```bash
   cd /Volumes/T7/Startup
   open jylee1286.xcodeproj
   ```

2. In Xcode:
   - Click on the blue **jylee1286** project icon in the navigator
   - Select the **jylee1286** target
   - Go to the **"Package Dependencies"** tab
   - Click the **"+"** button at the bottom
   - Enter: `https://github.com/supabase/supabase-swift.git`
   - Click **"Add Package"**
   - Select version: **"Up to Next Major Version"** starting from `2.0.0`
   - Select products:
     - ✅ Supabase (required)
     - ✅ Realtime (if you need real-time subscriptions)
     - ✅ PostgREST (if you need REST API)
     - ✅ Storage (if you need file storage)
     - ✅ Auth (if you need Supabase Auth instead of custom auth)
   - Click **"Add Package"**

**Option B: Via Package.swift (if you later create a package)**
```swift
dependencies: [
    .package(url: "https://github.com/supabase/supabase-swift.git", from: "2.0.0"),
]
```

### 2. Create a Supabase Project

1. Go to https://supabase.com
2. Click **"Start your project"** or **"New Project"**
3. Sign in with GitHub
4. Create a new project:
   - **Name**: `ZenFocus` (or whatever you want)
   - **Database Password**: Choose a strong password and save it
   - **Region**: Choose closest to your users
   - **Pricing Plan**: Start with Free tier
5. Wait for project to be created (~2 minutes)

### 3. Get Your Supabase Credentials

1. Once your project is ready, go to:
   **Settings** (gear icon) → **API**

2. Copy these values:
   - **Project URL**: `https://xxxxxxxxxxxxx.supabase.co`
   - **anon public key**: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...` (long string)

### 4. Configure Your App

Update the file `jylee1286/Supabase/SupabaseConfig.swift`:

```swift
enum SupabaseConfig {
    static let projectURL = "https://xxxxxxxxxxxxx.supabase.co"  // ← Your Project URL
    static let anonKey = "eyJhbGciOiJIUzI1NiIs..."              // ← Your anon public key
}
```

**⚠️ SECURITY NOTE**:
- The anon key is safe to include in your app (it's meant to be public)
- Never include your `service_role` key in the app (it bypasses Row Level Security)
- For production, consider using environment variables or a secure config file

### 5. Create Your Database Schema

Go to **SQL Editor** in Supabase Dashboard and run:

```sql
-- Create users table (example - adjust to your needs)
create table users (
  id uuid default gen_random_uuid() primary key,
  email text unique not null,
  display_name text,
  coins integer default 0,
  streak integer default 0,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Create screen_time table
create table screen_time (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references users(id) on delete cascade not null,
  app_name text not null,
  time_used_minutes integer default 0,
  limit_minutes integer default 60,
  date date not null,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null,
  unique(user_id, app_name, date)
);

-- Create challenges table
create table challenges (
  id uuid default gen_random_uuid() primary key,
  title text not null,
  description text,
  reward integer default 0,
  assigned_to uuid references users(id) on delete cascade,
  created_by uuid references users(id) on delete cascade,
  status text default 'pending',
  challenge_type text,
  target_value integer,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  completed_at timestamp with time zone
);

-- Create transactions table
create table transactions (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references users(id) on delete cascade not null,
  type text not null, -- 'earn' or 'spend'
  amount integer not null,
  item_name text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Enable Row Level Security
alter table users enable row level security;
alter table screen_time enable row level security;
alter table challenges enable row level security;
alter table transactions enable row level security;

-- Create policies (example - adjust based on your auth strategy)
-- Users can read their own data
create policy "Users can read own data"
  on users for select
  using (auth.uid() = id::text);

-- Users can update their own data
create policy "Users can update own data"
  on users for update
  using (auth.uid() = id::text);

-- Users can read their own screen time
create policy "Users can read own screen time"
  on screen_time for select
  using (auth.uid() = user_id::text);

-- Users can insert/update their own screen time
create policy "Users can manage own screen time"
  on screen_time for all
  using (auth.uid() = user_id::text);

-- Similar policies for challenges and transactions...
```

### 6. Use Supabase in Your App

**Example: Fetch data**
```swift
import SwiftUI

struct DashboardView: View {
    @State private var users: [User] = []

    var body: some View {
        List(users, id: \.id) { user in
            Text(user.displayName ?? "Unknown")
        }
        .task {
            await loadUsers()
        }
    }

    func loadUsers() async {
        do {
            users = try await SupabaseManager.shared.fetchUsers()
        } catch {
            print("Error loading users: \(error)")
        }
    }
}
```

**Example: Insert data**
```swift
func createUser() async {
    let newUser = User(
        id: nil,
        email: "user@example.com",
        displayName: "John Doe",
        createdAt: nil
    )

    do {
        try await SupabaseManager.shared.createUser(newUser)
        print("User created!")
    } catch {
        print("Error creating user: \(error)")
    }
}
```

### 7. Migrate from CloudKit (Optional)

If you want to replace CloudKit with Supabase:

1. **Update your models** to match Supabase tables
2. **Replace CloudKitManager calls** with SupabaseManager calls
3. **Update authentication** to use Supabase Auth (or keep your custom auth)
4. **Test thoroughly** before removing CloudKit code

Example migration:
```swift
// Before (CloudKit):
let user = try await userService.createUser(displayName: name, coins: 0, streak: 0)

// After (Supabase):
let user = User(id: nil, email: email, displayName: name, createdAt: nil)
try await SupabaseManager.shared.createUser(user)
```

---

## 🔐 Authentication Options

You have **two choices** for authentication:

### Option 1: Keep Your Custom Auth + Supabase Database
- ✅ Keep your existing KeychainHelper, AuthenticationManager
- ✅ Use Supabase only for database (no Supabase Auth)
- ✅ Link users by your custom user ID
- ⚠️ You manage all auth logic yourself

### Option 2: Use Supabase Auth
- ✅ Built-in email/password, OAuth, magic links
- ✅ Row Level Security (RLS) works automatically
- ✅ Less code to maintain
- ⚠️ Requires rewriting your auth flow

**Recommendation**: Start with Option 1 (keep your custom auth), then migrate to Supabase Auth later if needed.

---

## 📚 Additional Resources

- **Supabase Swift Docs**: https://github.com/supabase/supabase-swift
- **Supabase Documentation**: https://supabase.com/docs
- **SQL Tutorial**: https://supabase.com/docs/guides/database
- **Row Level Security**: https://supabase.com/docs/guides/auth/row-level-security

---

## ✅ Verification Checklist

- [ ] Added Supabase package to Xcode project
- [ ] Created Supabase project online
- [ ] Updated `SupabaseConfig.swift` with your credentials
- [ ] Created database tables in SQL Editor
- [ ] Enabled Row Level Security
- [ ] Created policies for your tables
- [ ] Tested basic operations (insert, fetch, update)
- [ ] App builds and runs without errors

---

## 🚫 What NOT to Do

- ❌ **Don't convert your app to a Swift Package** - you'll break your app
- ❌ **Don't commit your `service_role` key** - it's a secret
- ❌ **Don't disable Row Level Security** - it protects your data
- ❌ **Don't delete CloudKit code yet** - keep it as backup during migration

---

## 📦 Alternative: Create a Separate Package (Advanced)

If you want to create a **separate** Swift Package for shared code:

```bash
# Create a new directory for your package
cd /Volumes/T7
mkdir StartupKit
cd StartupKit

# Initialize Swift Package
swift package init --type library --name StartupKit

# Edit Package.swift to add Supabase
# Then import this package in your app via File > Add Package Dependency
```

But for now, just **add Supabase directly to your app** - it's simpler and works perfectly.
