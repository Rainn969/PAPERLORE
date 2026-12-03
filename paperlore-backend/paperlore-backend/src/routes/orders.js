import {Router} from 'express';
import db from '../config/database.js';
import {authenticate,allowRoles} from '../middleware/auth.js';
import crypto from 'node:crypto';
const router=Router();
router.post('/',authenticate,async(req,res,next)=>{
 const conn=await db.getConnection();
 try{
  const items=req.body.items;
  if(!Array.isArray(items)||!items.length)return res.status(400).json({success:false,message:'Cart is empty.'});
  await conn.beginTransaction();
  let total=0;const checked=[];
  for(const item of items){
   const qty=Number(item.quantity),id=Number(item.book_id);
   if(!Number.isInteger(qty)||qty<1||!Number.isInteger(id))throw Object.assign(new Error('Invalid order item.'),{status:400});
   const [rows]=await conn.execute('SELECT id,title,price,stock FROM books WHERE id=? FOR UPDATE',[id]);
   if(!rows.length)throw Object.assign(new Error('A selected book no longer exists.'),{status:404});
   if(rows[0].stock<qty)throw Object.assign(new Error(`Not enough stock for ${rows[0].title}.`),{status:400});
   const price=Number(rows[0].price),subtotal=price*qty;total+=subtotal;checked.push({id,qty,price,subtotal});
  }
  const code='PL-'+Date.now().toString(36).toUpperCase()+'-'+crypto.randomBytes(2).toString('hex').toUpperCase();
  const [order]=await conn.execute('INSERT INTO orders(user_id,order_code,total_amount,status) VALUES(?,?,?,?)',[req.user.id,code,total,'pending']);
  for(const x of checked){
   await conn.execute('INSERT INTO order_items(order_id,book_id,quantity,price,subtotal) VALUES(?,?,?,?,?)',[order.insertId,x.id,x.qty,x.price,x.subtotal]);
   await conn.execute('UPDATE books SET stock=stock-? WHERE id=?',[x.qty,x.id]);
  }
  await conn.commit();res.status(201).json({success:true,message:'Order placed.',data:{id:order.insertId,order_code:code,total_amount:total,status:'pending'}});
 }catch(e){await conn.rollback();next(e);}finally{conn.release();}
});
router.get('/my-orders',authenticate,async(req,res,next)=>{try{const [r]=await db.execute('SELECT * FROM orders WHERE user_id=? ORDER BY created_at DESC',[req.user.id]);res.json({success:true,data:r});}catch(e){next(e);}});
router.get('/',authenticate,allowRoles('admin'),async(req,res,next)=>{try{const [r]=await db.query('SELECT o.*,u.username FROM orders o JOIN users u ON u.id=o.user_id ORDER BY o.created_at DESC');res.json({success:true,data:r});}catch(e){next(e);}});
router.get('/:id',authenticate,async(req,res,next)=>{try{
 const [r]=await db.execute('SELECT * FROM orders WHERE id=?',[req.params.id]);
 if(!r.length)return res.status(404).json({success:false,message:'Order not found.'});
 if(req.user.role!=='admin'&&r[0].user_id!==req.user.id)return res.status(403).json({success:false,message:'Access denied.'});
 const [items]=await db.execute('SELECT oi.*,b.title,b.author FROM order_items oi JOIN books b ON b.id=oi.book_id WHERE oi.order_id=?',[req.params.id]);
 res.json({success:true,data:{...r[0],items}});
}catch(e){next(e);}});
router.patch('/:id/cancel',authenticate,async(req,res,next)=>{
 const conn=await db.getConnection();
 try{
  await conn.beginTransaction();const [r]=await conn.execute('SELECT * FROM orders WHERE id=? FOR UPDATE',[req.params.id]);
  if(!r.length)throw Object.assign(new Error('Order not found.'),{status:404});
  const o=r[0];if(req.user.role!=='admin'&&o.user_id!==req.user.id)throw Object.assign(new Error('Access denied.'),{status:403});
  if(o.status!=='pending')throw Object.assign(new Error('Only pending orders can be cancelled.'),{status:400});
  const [items]=await conn.execute('SELECT book_id,quantity FROM order_items WHERE order_id=?',[o.id]);
  for(const x of items)await conn.execute('UPDATE books SET stock=stock+? WHERE id=?',[x.quantity,x.book_id]);
  await conn.execute("UPDATE orders SET status='cancelled' WHERE id=?",[o.id]);await conn.commit();res.json({success:true,message:'Order cancelled.'});
 }catch(e){await conn.rollback();next(e);}finally{conn.release();}
});
router.patch('/:id/status',authenticate,allowRoles('admin'),async(req,res,next)=>{try{
 const allowed=['pending','confirmed','completed','cancelled'];if(!allowed.includes(req.body.status))return res.status(400).json({success:false,message:'Invalid status.'});
 await db.execute('UPDATE orders SET status=? WHERE id=?',[req.body.status,req.params.id]);res.json({success:true,message:'Order status updated.'});
}catch(e){next(e);}});
export default router;
