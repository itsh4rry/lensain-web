-- Jalankan setelah akun admin@gmail.com terdaftar di database lensa_in_db.
SELECT id, email, role
FROM users
WHERE email = 'admin@gmail.com';

UPDATE users
SET role = 'ADMIN'
WHERE email = 'admin@gmail.com';

SELECT id, email, role
FROM users
WHERE email = 'admin@gmail.com';
