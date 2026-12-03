import {Router} from 'express';
import db from '../config/database.js';
import {authenticate,allowRoles} from '../middleware/auth.js';
const router=Router();
router.get('/',authenticate,allowRoles('admin'),async(req,res,next)=>{try{const [r]=await db.query('SELECT id,username,email,full_name,role,created_at FROM users ORDER BY id DESC');res.json({success:true,data:r});}catch(e){next(e);}});
export default router;
