# SMARTDash Admin Panel

## Overview
The SMARTDash app now includes an admin panel for user management. This feature allows administrators to add, edit, and delete users from the system.

## Admin Access
- **Admin Email**: `demo@smartdash.com`
- **Admin Role**: Automatically assigned to users with email `demo@smartdash.com`
- **Access**: Admin panel is only visible to users with admin role

## Features

### User Management
1. **View Users**: See all registered users with their details
2. **Add Users**: Create new users with name, email, and role
3. **Edit Users**: Modify existing user information
4. **Delete Users**: Remove users from the system

### User Roles
- **Admin**: Full access to admin panel and all features
- **User**: Standard user access (no admin panel)

## How to Access Admin Panel

1. **Login**: Use `demo@smartdash.com` as your email
2. **Menu**: Tap the menu button (hamburger icon) in the top-right corner
3. **Admin Panel**: Click on "Admin Panel" button (only visible to admins)
4. **Manage Users**: Use the interface to manage users

## Demo Users
The system automatically initializes with the following demo users:

- **Admin User**: `demo@smartdash.com` (Admin role)
- **John Doe**: `john.doe@smartdash.com` (User role)
- **Jane Smith**: `jane.smith@smartdash.com` (User role)
- **Mike Wilson**: `mike.wilson@smartdash.com` (User role)

## Firebase Integration
- User data is stored in Firebase Realtime Database
- Database path: `/users/{userId}`
- User structure includes: id, email, name, role, createdAt

## Security
- Only users with admin role can access the admin panel
- Admin status is checked both on the client side and stored in Firebase
- User sessions are managed with SharedPreferences

## Technical Details

### Files Added/Modified
- `lib/admin_page.dart` - Main admin panel interface
- `lib/user_service.dart` - User management service
- `lib/initialize_demo_users.dart` - Demo user initialization
- `lib/homepage.dart` - Updated menu with admin access
- `lib/login_page.dart` - Updated to set user roles
- `lib/main.dart` - Added demo user initialization

### Dependencies
- `firebase_database` - For user data storage
- `shared_preferences` - For user session management
- `provider` - For state management

## Usage Instructions

### For Administrators
1. Login with admin credentials
2. Access admin panel from menu
3. Use the floating action button (+) to add new users
4. Tap edit/delete icons on user cards to modify/remove users
5. All changes are saved to Firebase in real-time

### For Regular Users
- Admin panel is not visible in the menu
- Standard app functionality remains unchanged

## Error Handling
- Network errors are displayed with retry options
- Form validation ensures data integrity
- Confirmation dialogs prevent accidental deletions
- Loading states provide user feedback 