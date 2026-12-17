const Database = require('better-sqlite3');
const path = require('node:path');
const fs = require('node:fs');
const dir = path.resolve(__dirname,'../../database');
const db = new Database(process.env.DB_PATH || path.join(dir,'dismacc.sqlite'));
db.pragma('foreign_keys = ON'); db.pragma('busy_timeout = 5000'); db.pragma('journal_mode = WAL');
function init(){
 if(!db.prepare("SELECT 1 FROM sqlite_master WHERE type='table' AND name='usuarios'").get()){
  for(const file of ['schema.sql','views.sql','seed.sql']) db.exec(fs.readFileSync(path.join(dir,file),'utf8'));
 }
}
module.exports={db,init};
