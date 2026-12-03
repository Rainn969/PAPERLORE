import dotenv from 'dotenv';
dotenv.config();
import app from './app.js';
import db from './config/database.js';
const port=process.env.PORT||3000;
try{
 await db.query('SELECT 1');
 app.listen(port,()=>console.log(`PAPERLORE API running at http://localhost:${port}`));
}catch(error){console.error('Cannot connect to MySQL:',error.message);process.exit(1);}
