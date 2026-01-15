# ACCOUNT-locker

A Clarity smart contract for managing account lock and unlock states with robust admin controls and emergency features.

## Features

- **User Self-Lock/Unlock:**  
  Users can lock or unlock their own accounts, optionally specifying a reason.

- **Admin Controls:**  
  Admins can lock or unlock any user, set unlock block heights, and specify reasons.

- **Ownership & Admin Management:**  
  The contract owner can add or remove admins.

- **Global Emergency Lock:**  
  The owner can enable or disable a global lock affecting all accounts.

- **Read-Only Views:**  
  Query lock status, global lock state, and lock info for any user.

- **Error Handling:**  
  Returns specific error codes for unauthorized actions, already locked/unlocked states, and global lock enforcement.

## Contract Overview

- `lock-self(reason)`  
  Lock your own account with an optional reason.

- `unlock-self`  
  Unlock your own account.

- `admin-lock(user, unlock-height, reason)`  
  Admin locks a user, optionally specifying unlock block height and reason.

- `admin-unlock(user)`  
  Admin unlocks a user.

- `add-admin(admin)`  
  Owner adds a new admin.

- `remove-admin(admin)`  
  Owner removes an admin.

- `enable-global-lock`  
  Owner enables the global lock.

- `disable-global-lock`  
  Owner disables the global lock.

- `is-locked(user)`  
  Read-only: Check if a user is currently locked.

- `is-globally-locked`  
  Read-only: Check if the global lock is active.

- `get-lock-info(user)`  
  Read-only: Get lock details for a user.

## Error Codes

- `u100` - Unauthorized
- `u101` - Already locked
- `u102` - Not locked
- `u103` - Global lock active

## Usage

Deploy the contract to your Stacks blockchain environment.  
Interact with the public functions as described above using your preferred Clarity-compatible tool or SDK.

## File Structure

- `contracts/ACCOUNT-locker.clar` — Main smart contract
- `tests/ACCOUNT-locker.test.ts` — (Optional) Test suite
- `settings/` — Network configuration files

