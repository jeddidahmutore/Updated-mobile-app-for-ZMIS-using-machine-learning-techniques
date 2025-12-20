# Reset PostgreSQL Password on Windows

## Method 1: Using pg_hba.conf (Recommended)

### Step 1: Find PostgreSQL Installation Directory

PostgreSQL is typically installed in one of these locations:
- `C:\Program Files\PostgreSQL\15\data\`
- `C:\Program Files\PostgreSQL\14\data\`
- `C:\Program Files\PostgreSQL\13\data\`

Open Command Prompt as **Administrator** and check:

```cmd
dir "C:\Program Files\PostgreSQL" /b
```

This will show you which version is installed (e.g., 15, 14, 13).

### Step 2: Backup pg_hba.conf

Navigate to the data directory and backup the configuration file:

```cmd
cd "C:\Program Files\PostgreSQL\15\data"
copy pg_hba.conf pg_hba.conf.backup
```

### Step 3: Edit pg_hba.conf

Open `pg_hba.conf` with Notepad as Administrator:

```cmd
notepad pg_hba.conf
```

Find these lines near the bottom (IPv4 local connections):

```
# IPv4 local connections:
host    all             all             127.0.0.1/32            scram-sha-256
```

Or it might be:
```
host    all             all             127.0.0.1/32            md5
```

**Change the last word to `trust`:**

```
# IPv4 local connections:
host    all             all             127.0.0.1/32            trust
```

Save and close Notepad.

### Step 4: Restart PostgreSQL Service

Open **Services** (press `Win + R`, type `services.msc`, press Enter)

Or use Command Prompt as Administrator:

```cmd
REM Stop PostgreSQL service (replace 15 with your version)
net stop postgresql-x64-15

REM Start PostgreSQL service
net start postgresql-x64-15
```

Or use PowerShell as Administrator:

```powershell
Restart-Service postgresql-x64-15
```

### Step 5: Connect Without Password

Now you can connect to PostgreSQL without a password:

```cmd
psql -U postgres
```

If `psql` is not in PATH, use the full path:

```cmd
"C:\Program Files\PostgreSQL\15\bin\psql.exe" -U postgres
```

### Step 6: Reset the Password

Once connected to psql, run:

```sql
ALTER USER postgres WITH PASSWORD 'your_new_password';
```

Choose a strong password and remember it this time! For example:
```sql
ALTER USER postgres WITH PASSWORD 'MyNewPassword123!';
```

Type `\q` to quit psql.

### Step 7: Restore pg_hba.conf

Open `pg_hba.conf` again:

```cmd
cd "C:\Program Files\PostgreSQL\15\data"
notepad pg_hba.conf
```

Change `trust` back to `scram-sha-256` or `md5`:

```
# IPv4 local connections:
host    all             all             127.0.0.1/32            scram-sha-256
```

Save and close.

### Step 8: Restart PostgreSQL Service Again

```cmd
net stop postgresql-x64-15
net start postgresql-x64-15
```

### Step 9: Test New Password

```cmd
psql -U postgres
```

Enter your new password when prompted.

---

## Method 2: Using Windows GUI (Easier)

### Option A: Through pgAdmin

1. Open **pgAdmin 4** (installed with PostgreSQL)
2. If you previously saved the password in pgAdmin, it might auto-connect
3. Right-click on "PostgreSQL 15" → Properties → Connection
4. Check if password is saved there

### Option B: Through Windows Registry (Advanced)

⚠️ **Use with caution - editing registry can be dangerous**

1. Press `Win + R`, type `regedit`, press Enter
2. Navigate to: `HKEY_LOCAL_MACHINE\SOFTWARE\PostgreSQL\Installations\postgresql-x64-15`
3. Look for password-related entries (rarely stored here)

---

## Method 3: Quick Script (Automated)

Save this as `reset_postgres_password.bat` and run as Administrator:

```batch
@echo off
echo ============================================
echo PostgreSQL Password Reset Script
echo ============================================
echo.

REM Set PostgreSQL version (change if needed)
set PG_VERSION=15
set PG_DATA=C:\Program Files\PostgreSQL\%PG_VERSION%\data
set PG_BIN=C:\Program Files\PostgreSQL\%PG_VERSION%\bin

echo Step 1: Backing up pg_hba.conf...
copy "%PG_DATA%\pg_hba.conf" "%PG_DATA%\pg_hba.conf.backup"

echo Step 2: Modifying pg_hba.conf for trust authentication...
powershell -Command "(gc '%PG_DATA%\pg_hba.conf') -replace 'scram-sha-256', 'trust' -replace 'md5', 'trust' | Out-File -encoding ASCII '%PG_DATA%\pg_hba.conf'"

echo Step 3: Restarting PostgreSQL service...
net stop postgresql-x64-%PG_VERSION%
net start postgresql-x64-%PG_VERSION%

echo.
echo ============================================
echo PostgreSQL is now in TRUST mode
echo ============================================
echo.
echo Connect with: psql -U postgres
echo Then run: ALTER USER postgres WITH PASSWORD 'your_new_password';
echo.
echo After changing password, run: restore_postgres_auth.bat
echo.
pause
```

And this as `restore_postgres_auth.bat`:

```batch
@echo off
echo ============================================
echo Restoring PostgreSQL Authentication
echo ============================================
echo.

set PG_VERSION=15
set PG_DATA=C:\Program Files\PostgreSQL\%PG_VERSION%\data

echo Restoring pg_hba.conf from backup...
copy "%PG_DATA%\pg_hba.conf.backup" "%PG_DATA%\pg_hba.conf"

echo Restarting PostgreSQL service...
net stop postgresql-x64-%PG_VERSION%
net start postgresql-x64-%PG_VERSION%

echo.
echo ============================================
echo Authentication restored!
echo ============================================
echo.
pause
```

---

## Troubleshooting

### "Access Denied" when editing pg_hba.conf
- Make sure you're running Command Prompt or Notepad as **Administrator**
- Right-click → "Run as administrator"

### "Service not found"
Check the exact service name:
```cmd
sc query | findstr postgresql
```

The service might be named differently like:
- `postgresql-x64-15`
- `postgresql-x64-14`
- `PostgreSQL`

### "psql is not recognized"
Add PostgreSQL to PATH or use full path:
```cmd
"C:\Program Files\PostgreSQL\15\bin\psql.exe" -U postgres
```

### Can't find PostgreSQL installation
Search in File Explorer:
- Press `Win + E`
- Search for: `pg_hba.conf`
- This will show you where PostgreSQL is installed

---

## After Resetting Password

1. **Create ZMIS database user:**
```sql
psql -U postgres

CREATE USER zmis_user WITH PASSWORD 'zmis_password';
CREATE DATABASE zmis_db OWNER zmis_user;
GRANT ALL PRIVILEGES ON DATABASE zmis_db TO zmis_user;
\q
```

2. **Update your .env file:**
```
DB_PASSWORD=your_new_postgres_password
```

---

## Important Notes

- ⚠️ Always backup `pg_hba.conf` before editing
- 🔒 Never leave PostgreSQL in "trust" mode - it allows anyone to connect without a password
- 📝 Write down your new password somewhere safe
- 🔄 Remember to restore the original authentication method after resetting

---

**Last Updated**: 2025-11-18
