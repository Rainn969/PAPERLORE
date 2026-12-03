import {Router} from 'express';
import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import db from '../config/database.js';
import {authenticate} from '../middleware/auth.js';
const router=Router();
function sign(user){return jwt.sign({id:user.id,username:user.username,role:user.role},process.env.JWT_SECRET,{expiresIn:process.env.JWT_EXPIRES_IN||'7d'});}
router.post('/register',async(req,res,next)=>{
 try{
  const {username,email,password,full_name}=req.body;
  if(!username||!email||!password||!full_name)return res.status(400).json({success:false,message:'All registration fields are required.'});
  if(password.length<8)return res.status(400).json({success:false,message:'Password must be at least 8 characters.'});
  const [exists]=await db.execute('SELECT id FROM users WHERE username=? OR email=?',[username,email]);
  if(exists.length)return res.status(409).json({success:false,message:'Username or email is already registered.'});
  const hash=await bcrypt.hash(password,12);
  const [r]=await db.execute('INSERT INTO users(username,email,password,full_name,role) VALUES(?,?,?,?,?)',[username,email,hash,full_name,'customer']);
  const user={id:r.insertId,username,email,full_name,role:'customer'};
  res.status(201).json({success:true,message:'Account created.',data:{token:sign(user),user}});
 }catch(e){next(e);}
});
router.post('/login',async(req,res,next)=>{
 try{
  const {identifier,password}=req.body;
  if(!identifier||!password)return res.status(400).json({success:false,message:'Identifier and password are required.'});
  const [rows]=await db.execute('SELECT * FROM users WHERE username=? OR email=? LIMIT 1',[identifier,identifier]);
  if(!rows.length||!(await bcrypt.compare(password,rows[0].password)))return res.status(401).json({success:false,message:'Incorrect username/email or password.'});
  const u=rows[0],user={id:u.id,username:u.username,email:u.email,full_name:u.full_name,role:u.role};
  res.json({success:true,message:'Login successful.',data:{token:sign(user),user}});
 }catch(e){next(e);}
});
router.get('/me',authenticate,async(req,res,next)=>{
 try{const [r]=await db.execute('SELECT id,username,email,full_name,role,created_at FROM users WHERE id=?',[req.user.id]);if(!r.length)return res.status(404).json({success:false,message:'User not found.'});res.json({success:true,data:r[0]});}catch(e){next(e);}
});
export default router;
