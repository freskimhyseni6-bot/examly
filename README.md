# Examly — PHP 8.2 + MySQL exam platform

## Run on Laragon
1. Copy this folder to `C:\laragon\www\examly`.
2. Start Laragon → **Start All** (Apache + MySQL). Laragon's auto virtual host serves it at **http://examly.test**
   (if not: Menu → Apache → *Reload*, or right-click Laragon → Preferences → enable "Auto virtual hosts").
3. Open phpMyAdmin (Menu → Database → phpMyAdmin) → **Import** → choose `database.sql` → Go.
4. If your MySQL user/password differ from root/empty, edit `config/config.php`.
5. Browse to http://examly.test

## Demo accounts
| Role | Email | Password |
|---|---|---|
| Admin | admin@examly.test | Admin@123 |
| Teacher | teacher1@examly.test / teacher2@examly.test | Teacher@123 |
| Student | student1…student5@examly.test | Student@123 |
