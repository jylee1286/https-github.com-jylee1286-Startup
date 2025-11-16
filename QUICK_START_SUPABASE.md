# Quick Start: Adding Supabase to Your iOS App

## 🎯 What You Should Do

**Add Supabase to your existing iOS app** - NOT convert your app to a Swift Package.

Your app is a complete iOS application with UI, assets, and app-specific code. Converting it to a Swift Package would break it.

---

## 📋 Quick Steps

### 1. Add Supabase Package Dependency

```bash
# Open your project
cd /Volumes/T7/Startup
open jylee1286.xcodeproj
```

In Xcode:
1. Click project icon → Select target → "Package Dependencies" tab
2. Click "+" button
3. Enter: `https://github.com/supabase/supabase-swift.git`
4. Add version `2.0.0` or later
5. Select products: `Supabase`, `Realtime`, `PostgREST`, `Storage`, `Auth`
6. Click "Add Package"

### 2. Create Supabase Project

1. Go to https://supabase.com
2. Create new project
3. Get your **Project URL** and **anon key** from Settings → API

### 3. Configure Your App

Edit `jylee1286/Supabase/SupabaseConfig.swift`:

```swift
enum SupabaseConfig {
    static let projectURL = "https://your-project.supabase.co"  // ← Paste your URL
    static let anonKey = "eyJhbGci..."                          // ← Paste your anon key
}
```

### 4. Create Database Tables

In Supabase Dashboard → SQL Editor, run the SQL from `SUPABASE_SETUP.md` (section 5).

### 5. Use Supabase in Your Code

```swift
// Example: Save user data
let user = User(
    id: nil,
    email: "user@example.com",
    displayName: "John Doe",
    createdAt: nil
)

try await SupabaseManager.shared.createUser(user)
```

### 6. Build and Test

Press ⌘R to build and run. Check console for:
```
✅ Supabase client initialized
```

---

## 📁 Files Created for You

I've already created these files in your project:

1. **`jylee1286/Supabase/SupabaseManager.swift`**
   - Singleton manager for Supabase operations
   - Example methods for CRUD operations
   - Auth, database, and storage helpers

2. **`jylee1286/Supabase/SupabaseConfig.swift`**
   - Configuration file for your credentials
   - Update this with your Supabase project details

3. **`SUPABASE_SETUP.md`**
   - Complete setup guide
   - Database schema examples
   - Migration strategies

4. **`DATA_PERSISTENCE_FIXES.md`**
   - Documents recent fixes to data persistence
   - Explains how local storage works

---

## ⚠️ Common Mistakes to Avoid

### ❌ DON'T: Convert Your App to a Swift Package

```bash
# This would BREAK your app:
mkdir -p Sources/Startup
mv jylee1286/* Sources/Startup/
# ❌ Your app would stop working!
```

### ✅ DO: Add Supabase as a Package Dependency

Your app stays an app. Supabase is just a library you use within it.

---

## 🔄 Migration Path (CloudKit → Supabase)

If you want to replace CloudKit with Supabase:

### Phase 1: Keep Both (Current)
- Keep CloudKit and custom auth
- Add Supabase alongside
- Test Supabase with new features

### Phase 2: Dual Write (Testing)
- Write to both CloudKit and Supabase
- Read from Supabase
- Compare results for accuracy

### Phase 3: Supabase Only (Migration Complete)
- Remove CloudKit dependencies
- Use only Supabase
- Deploy to production

**Recommendation**: Start with Phase 1. Don't rush the migration.

---

## 📦 If You REALLY Want a Swift Package (Advanced)

If you want to **extract shared code** into a separate package while keeping your app:

### Create a Separate Package

```bash
# Create new package directory (outside your app)
cd /Volumes/T7
mkdir StartupKit
cd StartupKit

# Initialize package
swift package init --type library --name StartupKit

# Edit Package.swift
cat > Package.swift << 'EOF'
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StartupKit",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "StartupKit", targets: ["StartupKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/supabase/supabase-swift.git", from: "2.0.0"),
    ],
    targets: [
        .target(
            name: "StartupKit",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift")
            ]
        ),
    ]
)
EOF

# Initialize git
git init
git add .
git commit -m "Initial commit"

# Create GitHub repo and push
git remote add origin https://github.com/jylee1286/StartupKit.git
git push -u origin main
```

### Use the Package in Your App

In Xcode:
1. File → Add Package Dependency
2. Enter: `https://github.com/jylee1286/StartupKit.git`
3. Add to your app

### What Goes in the Package?

Move **shared, reusable code** to the package:
- ✅ Models (User, Challenge, etc.)
- ✅ API clients (SupabaseManager)
- ✅ Utilities and helpers
- ✅ Business logic

Keep **app-specific code** in your app:
- ✅ Views and UI
- ✅ ViewModels
- ✅ App entry point (StartupApp.swift)
- ✅ Assets and resources

---

## 🎓 Example: Package Structure

```
StartupKit/                          # Separate package repo
├── Package.swift
└── Sources/
    └── StartupKit/
        ├── Models/
        │   ├── User.swift
        │   └── Challenge.swift
        ├── Services/
        │   ├── SupabaseManager.swift
        │   └── AuthService.swift
        └── Utilities/
            └── Extensions.swift

Startup/                             # Your iOS app repo
├── jylee1286.xcodeproj
└── jylee1286/
    ├── StartupApp.swift
    ├── Views/
    │   ├── DashboardView.swift
    │   └── ChallengesView.swift
    └── ViewModels/
        └── DashboardViewModel.swift
```

The app imports the package:
```swift
import StartupKit

// Use models from package
let user = User(...)
let manager = SupabaseManager.shared
```

---

## 🚀 Recommended Approach

**For now**:
1. ✅ Add Supabase directly to your app
2. ✅ Test it out with simple operations
3. ✅ Keep CloudKit as backup

**Later** (if needed):
1. Extract shared code to a package
2. Migrate from CloudKit to Supabase
3. Publish package to GitHub

Don't overcomplicate things. Start simple.

---

## 📞 Next Steps

1. **Add Supabase package** to Xcode (via GUI)
2. **Create Supabase project** online
3. **Update config** with your credentials
4. **Create database tables** (run SQL)
5. **Test basic operations** (insert, fetch)
6. **Build on it** incrementally

**Read**: `SUPABASE_SETUP.md` for detailed instructions.

---

## ✅ Checklist

- [ ] Added Supabase package to Xcode project
- [ ] Created Supabase project online
- [ ] Updated `SupabaseConfig.swift` with credentials
- [ ] Created database tables in SQL Editor
- [ ] App builds successfully
- [ ] Tested basic Supabase operations
- [ ] Committed changes to git
- [ ] Pushed to GitHub

**You're ready to use Supabase!** 🎉
