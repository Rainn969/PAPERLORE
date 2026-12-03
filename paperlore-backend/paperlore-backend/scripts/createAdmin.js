import dotenv from 'dotenv';
dotenv.config();
import bcrypt from 'bcryptjs';
import db from '../src/config/database.js';
try{
 const username=process.env.ADMIN_USERNAME||'admin';
 const email=process.env.ADMIN_EMAIL||'admin@paperlore.local';
 const password=process.env.ADMIN_PASSWORD||'Admin123!';
 const hash=await bcrypt.hash(password,12);
 await db.execute(
  `INSERT INTO users(username,email,password,full_name,role) VALUES(?,?,?,?, 'admin')
   ON DUPLICATE KEY UPDATE password=VALUES(password),role='admin'`,
  [username,email,hash,'PAPERLORE Administrator']
 );
 console.log(`Admin account ready. Username: ${username}`);
 console.log('Change the default password after first login.');
} catch(e){console.error(e.message);process.exitCode=1;}
finally{await db.end();}
