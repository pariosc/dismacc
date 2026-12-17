const users=require('../models/user.model');const catalog=require('../models/catalog.model');const {id}=require('../utils/validation');
function page(req,res){const rows=users.list();res.render('users',{title:'Usuarios',rows,edit:rows.find(u=>u.id===Number(req.query.editar)),sucursales:catalog.rows('sucursales'),clientes:catalog.rows('clientes')});}
function save(req,res){users.save.immediate(req.body,req.user.id,req.body.id?id(req.body.id):null);req.session.flash='Usuario actualizado.';res.redirect('/administracion/usuarios');}
function toggle(req,res){users.toggle.immediate(id(req.body.id),req.user.id);req.session.flash='Estado actualizado.';res.redirect('/administracion/usuarios');}module.exports={page,save,toggle};
