# KEYFLOW COACH — Local server

This version uses a local Node.js server and a SQLite database. It does not call Cloudflare, Supabase, or an external API.

## Windows 11 setup

1. Install Node.js 20.11 or newer.
2. Download/clone this repository to your PC.
3. Open PowerShell in the repository folder.
4. Create your private environment file:

   ```powershell
   Copy-Item .env.example .env
   notepad .env
   ```

5. In `.env`, replace `ADMIN_PASSWORD` with a unique password of at least 16 characters. Do not share it and do not upload `.env` to GitHub.
6. Install the SQLite dependency and start the server:

   ```powershell
   npm install
   npm start
   ```

7. Open **http://127.0.0.1:3000** in your browser.

The database is created automatically at `data/keyflow.sqlite`. It stays on this computer. Keep the `data` folder backed up if you want to preserve accounts and training progress.

## Security notes

- The server binds to loopback only (127.0.0.1); other computers cannot connect.
- User passwords are stored as scrypt hashes with random salts, not as plain text.
- Session tokens are random and only their SHA-256 hashes are stored in SQLite.
- Login and admin login attempts are rate-limited.
- Admin authentication is checked by the server using the password in the private `.env` file.
- The database, `.env`, and installed dependencies are excluded from Git.
- Do not deploy this local configuration directly to the public internet. Public deployment needs HTTPS, secure cookies, persistent storage, backups, and additional production hardening.

## Existing browser data

Old localStorage accounts and their passwords are not automatically imported as accounts. Create a new account through the local server. Browser storage is separated by website address (origin), so data saved on GitHub Pages or a file opened with file:// may not be visible on localhost. A separate export/import migration would be needed for those cases.
