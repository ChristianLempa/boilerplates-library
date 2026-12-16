// The image runs this script against the loopback-only initialization server.
const fs = require('fs');
const database = db.getName();
if (['admin', 'config', 'local'].includes(database.toLowerCase())) {
  throw new Error('Choose a non-system application database.');
}

function readPassword(path) {
  const value = fs.readFileSync(path, 'utf8').replace(/\r?\n$/, '');
  if (!value.trim() || /[\r\n]/.test(value)) {
    throw new Error(`Expected a single non-empty password in ${path}`);
  }
  return value;
}

const rootPassword = readPassword('/run/secrets/mongodb_root_password');
const appPassword = readPassword('/run/secrets/mongodb_app_password');
if (rootPassword === appPassword) {
  throw new Error('Use different passwords for the administrator and application.');
}

db.getSiblingDB('admin').createUser({
  user: process.env.MONGODB_ROOT_USERNAME,
  pwd: rootPassword,
  roles: ['root'],
  mechanisms: ['SCRAM-SHA-256'],
});
db.createUser({
  user: process.env.MONGODB_APP_USERNAME,
  pwd: appPassword,
  roles: [{role: 'readWrite', db: database}],
  mechanisms: ['SCRAM-SHA-256'],
});
